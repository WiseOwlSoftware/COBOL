---
title: Floating-point items in arithmetic
description: How an expression with a FLOAT-SHORT, FLOAT-LONG or FLOAT-EXTENDED item is evaluated, how its value is stored in a fixed-point item, and how to get exact results.
sidebar:
  order: 9
---

A `FLOAT-SHORT`, `FLOAT-LONG` or `FLOAT-EXTENDED` item (and the extensions `COMP-1` and `COMP-2`) holds an IEEE 754
binary floating-point value. `FLOAT-SHORT` is binary32, and `FLOAT-LONG` and `FLOAT-EXTENDED` are binary64. Choosing one
of them chooses binary floating-point arithmetic, with its usual rounding. This page says where that arithmetic applies
and what it does to a fixed-point result.

## The rule

An arithmetic expression that has a floating-point **item** as an operand, or a floating-point item as a receiver, is
evaluated entirely in IEEE binary64. Every other operand is converted to binary64 first: a fixed-point item, a literal, or
the result of a function such as `FUNCTION EXP10`. An expression with no floating-point item is evaluated in decimal, and
is exact wherever the standard defines an exact value.

Native arithmetic, the default, is "an implementor-defined method of evaluating an arithmetic expression" (ISO/IEC
1989:2023, 8.8.1.3). This rule is the determination for it, recorded in the conformance statement as A.1 item 123.

## Storing a floating-point value in a fixed-point item

When the receiver has room for every digit of the value, the exact value is stored. A whole number always is: 2 to the
power 60 in a `FLOAT-LONG` item moves to `PIC 9(19)` as 1152921504606846976. Otherwise a `FLOAT-SHORT`, `FLOAT-LONG` or
`FLOAT-EXTENDED` value is converted to the shortest decimal that reads back to the same floating-point value, the decimal
that `DISPLAY` shows. That decimal is then stored by the rules of the receiver: extra digits are truncated, or rounded
when `ROUNDED` is specified. A `MOVE` and a `COMPUTE` of the same item store the same digits.

So an amount you move to a floating-point item comes back whole: 0.29 in a `FLOAT-LONG` or a `FLOAT-SHORT` item moves to
`PIC 9V99` as 0.29.

These values do not all come back whole:

- The result of a calculation, as the next section shows.
- An amount a `COMPUTE` without `ROUNDED` stored in the floating-point item. ISO COBOL truncates that result to the
  format, so `COMPUTE L = 0.1` stores the value just below 0.1, 0.09999999999999999, and `MOVE L TO R` with `R PIC 9V9`
  stores 0.0. Use `MOVE 0.1 TO L`, or `COMPUTE L ROUNDED = 0.1`, which store the nearest value.
- A `FLOAT-SHORT` item inside a larger expression, described below.
- A `FLOAT-BINARY-32` or `FLOAT-BINARY-64` item. The standard gives it its exact value: with 0.29 in a `FLOAT-BINARY-64`
  item, which is 0.28999999999999998…, a `MOVE` to `PIC 9V99` stores 0.28.

## Errors of the calculation remain

Many decimal fractions have no exact binary form, and binary arithmetic on them can give a result just below the decimal
you expect. That error is in the result before it is stored. Without `ROUNDED` the extra digits are truncated, and the
last digit can be one too low.

```cobol
       01 A1 USAGE FLOAT-LONG VALUE 0.1.
       01 A2 USAGE FLOAT-LONG VALUE 0.2.
       01 A7 USAGE FLOAT-LONG VALUE 0.7.
       01 ZF USAGE FLOAT-LONG VALUE 0.
       01 D1 PIC 9V9 VALUE 0.1.
       01 D2 PIC 9V9 VALUE 0.2.
       01 R  PIC S9V9(19).
       01 R2 PIC 9V99.
       01 R6 PIC 9V9(6).
       ...
           COMPUTE R = A1 + A2
           COMPUTE R = D1 + D2
           COMPUTE R2 = A7 + A1
           COMPUTE R2 ROUNDED = A7 + A1
           COMPUTE R6 = ZF + FUNCTION EXP10 (-6)
```

| Statement | Stored |
|---|---|
| `COMPUTE R = A1 + A2` (floating-point items) | `+0.3000000000000000400` |
| `COMPUTE R = D1 + D2` (fixed-point items) | `+0.3000000000000000000` |
| `COMPUTE R2 = A7 + A1` | `0.79` |
| `COMPUTE R2 ROUNDED = A7 + A1` | `0.80` |
| `COMPUTE R6 = ZF + FUNCTION EXP10 (-6)` | `0.000001` |

The third line is the surprise. In binary64, 0.7 + 0.1 is 0.7999999999999999, and truncating that to two decimal places
gives 0.79. The same can happen in `FUNCTION SUM`, `RANGE`, `MEAN` and `MIDRANGE` with a floating-point argument.

A `FLOAT-SHORT` item holds about seven digits. In an expression with an operator it is converted to binary64 first, and
binary64 shows the digits past those seven: with 0.29 in the `FLOAT-SHORT` item `S`, `COMPUTE R2 = S` stores 0.29, and
`COMPUTE R2 = S + 0` stores 0.28, because the binary64 value is 0.28999999165534973. `ADD S TO R2` is such an
expression too.

## Getting exact results

- **Use fixed-point items** (`PIC S9(n)V9(m)` with `DISPLAY`, `PACKED-DECIMAL` or `BINARY` usage) for values that must
  be exact, such as money. Their arithmetic is decimal and exact.
- **Use `ROUNDED`** when the result of a floating-point calculation is stored into a fixed-point item, so a result just
  below a decimal rounds to it instead of being truncated.
- **Use `FLOAT-LONG`** rather than `FLOAT-SHORT` for values that take part in calculations.

## Other compilers

GnuCOBOL 3.2 converts each floating-point operand to decimal before it adds, so it stores `.2999999999999999750` for
`A1 + A2`. IBM Enterprise COBOL rounds a floating-point value that is stored in a fixed-point item, with or without
`ROUNDED`; ISO COBOL truncates it without `ROUNDED`. A program moved from either that stores a calculated floating-point
result into a fixed-point item without `ROUNDED` can therefore differ in its last digit. See
[Migrating](../../migrating/).
