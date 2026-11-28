---
title: "PB6241 finding — ZeroTokenRewriter.AdjacentIndex is one more hand-written default-channel walker"
note: PB6241
date: 2026-11-28
source: E:/COBOL-coord/scratch/reports/w20262184h-PB6250-report.md (New defects 1)
---

A tenth site of this note's mechanism: `src/WiseOwl.Cobol.Frontend/Parsing/ZeroTokenRewriter.cs:208`
(`ZeroTokenRewriter.AdjacentIndex(IList<IToken>, int, bool)`) walks a token list by hand, skipping hidden-channel
tokens to find the nearest default-channel neighbour. It runs before a token stream exists, so it cannot use a
stream-based reader; the unification this note plans takes it by giving the one walker a `TokenSpan`/token-list
overload, so the rewriter and the parser's nine sites read the next default token through one member. Behavior-neutral;
no new harm.
