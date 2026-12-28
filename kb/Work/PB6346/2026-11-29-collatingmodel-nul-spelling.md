# PB6346 addendum 2026-11-29 - another spelling of the LOW-VALUE fallback: CollatingModel

A later finding on the same root (the LOW-VALUE rule written more than once, with different spellings of the native fallback).

`src/WiseOwl.Cobol.Compiler/Binding/CollatingModel.cs:211` and `:271` (both `public char LowValue => Table?.LowValue ?? (char)0;`) spell the native LOW-VALUE as the NUL character, where the rest of the code uses `NativeCollatingSequence.LowValue`. The values are equal, so this is process only; the PB6346 unify wave should fold these two sites into the one rule. `CollatingModel.cs:135` (`high > (char)0`) is a loop bound, not a LOW-VALUE, and stays. Source: clerk brief 2026-11-29 (a review lead of the merge 964ebac6d4/#2172 batch). Read at main 964ebac6d4.
