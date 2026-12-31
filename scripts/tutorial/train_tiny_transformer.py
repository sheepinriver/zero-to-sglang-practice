#!/usr/bin/env python3
"""一个用于学习的字符级自回归 Transformer；默认语料为教学构造。"""
import argparse
import random
from pathlib import Path
import torch
from torch import nn
from torch.nn import functional as F

SAMPLE = """雨落窗前石，风摇院里花。
山云归小径，溪水绕人家。
灯明书影静，夜色入窗纱。
晨光穿竹叶，鸟语过篱笆。
""" * 60

class TinyTransformer(nn.Module):
    def __init__(self, vocab_size, context=16, width=32, heads=4):
        super().__init__()
        self.context = context
        self.token_embedding = nn.Embedding(vocab_size, width)
        self.position_embedding = nn.Embedding(context, width)
        block = nn.TransformerEncoderLayer(width, heads, width * 2, dropout=0.0,
                                            batch_first=True, norm_first=True)
        self.blocks = nn.TransformerEncoder(block, num_layers=1, enable_nested_tensor=False)
        self.final_norm = nn.LayerNorm(width)
        self.head = nn.Linear(width, vocab_size)

    def forward(self, ids):
        length = ids.size(1)
        positions = torch.arange(length, device=ids.device)
        x = self.token_embedding(ids) + self.position_embedding(positions)
        # True 表示禁止注意（nn.MultiheadAttention 的约定），上三角的未来位置因此被遮住。
        future = torch.triu(torch.ones(length, length, dtype=torch.bool, device=ids.device), diagonal=1)
        x = self.blocks(x, mask=future)
        return self.head(self.final_norm(x))

@torch.no_grad()
def sample(model, prompt, char_to_id, chars, count, generator):
    ids = [char_to_id[c] for c in prompt]
    for _ in range(count):
        x = torch.tensor([ids[-model.context:]], dtype=torch.long)
        logits = model(x)[0, -1]
        next_id = torch.multinomial(F.softmax(logits, dim=-1), 1, generator=generator).item()
        ids.append(next_id)
    return ''.join(chars[i] for i in ids)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--data', type=Path, help='UTF-8 文本；默认使用自拟短句')
    parser.add_argument('--steps', type=int, default=200)
    parser.add_argument('--seed', type=int, default=42)
    parser.add_argument('--prompt', default='山')
    args = parser.parse_args()
    if args.steps < 1:
        parser.error('--steps 必须大于 0')
    text = args.data.read_text(encoding='utf-8') if args.data else SAMPLE
    if len(text) < 100:
        parser.error('文本至少需要 100 个字符')
    chars = sorted(set(text))
    if len(chars) < 2:
        parser.error('文本至少需要两个不同字符')
    char_to_id = {char: i for i, char in enumerate(chars)}
    if not args.prompt or any(c not in char_to_id for c in args.prompt):
        parser.error('--prompt 必须非空且所有字符都出现在文本里')
    # 词表由完整文本构造，以避免验证集里出现词表外字符。
    # 训练和验证窗口按原文顺序分开，不能据此声称真实泛化能力。
    cut = int(len(text) * 0.8)
    encoded = torch.tensor([char_to_id[c] for c in text], dtype=torch.long)
    train, valid = encoded[:cut], encoded[cut:]
    context, batch = 16, 16
    if min(len(train), len(valid)) <= context:
        parser.error('训练和验证片段均需超过 16 个字符')
    torch.manual_seed(args.seed)
    torch.set_num_threads(1)
    rng = random.Random(args.seed)
    model = TinyTransformer(len(chars), context=context)
    optimizer = torch.optim.AdamW(model.parameters(), lr=0.003)
    def batches(data, rnd):
        starts = [rnd.randrange(len(data) - context) for _ in range(batch)]
        x = torch.stack([data[i:i + context] for i in starts])
        y = torch.stack([data[i + 1:i + context + 1] for i in starts])
        return x, y
    fixed_x, fixed_y = batches(valid, random.Random(args.seed + 1))
    def validation_loss():
        model.eval()
        with torch.no_grad():
            logits = model(fixed_x)
            return F.cross_entropy(logits.reshape(-1, len(chars)), fixed_y.reshape(-1)).item()
    print(f'字符数={len(text)} 词表={len(chars)} 训练={len(train)} 验证={len(valid)}')
    print(f'初始验证损失={validation_loss():.4f}')
    model.train()
    for step in range(1, args.steps + 1):
        x, y = batches(train, rng)
        logits = model(x)
        loss = F.cross_entropy(logits.reshape(-1, len(chars)), y.reshape(-1))
        optimizer.zero_grad(set_to_none=True)
        loss.backward()
        optimizer.step()
        if step == 1 or step % 50 == 0 or step == args.steps:
            print(f'步骤={step:4} 训练损失={loss.item():.4f}')
    print(f'最终验证损失={validation_loss():.4f}')
    print('生成示例（随机抽样）:', sample(model, args.prompt, char_to_id, chars, 40,
                                       torch.Generator().manual_seed(args.seed + 2)).replace('\n', ' / '))

if __name__ == '__main__':
    main()
