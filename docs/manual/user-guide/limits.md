---
title: Limits of the compiler
description: How long an expression and an argument list may be and how deep statements may nest before the compiler refuses the source.
sidebar:
  order: 12
---

The standard sets no limit on the length of an expression, on the number of arguments or parameters or on the depth of nested statements. Wise Owl COBOL sets the
limits below, on every back end and at every edition. They are far above what a person writes; a program that generates
COBOL can reach them. What a transaction over files promises, and what can go wrong with one, is in
[Transactions](../files/#transactions).

| What | The most |
|---|---|
| Operators in one expression or condition, counting those inside its parentheses, subscripts and function arguments | 8,000 |
| Operands written in one ADD or SUBTRACT statement | 8,000 |
| Arguments of one CALL or INVOKE statement | 8,000 |
| Names and numbers in the operands of one STRING, UNSTRING or INSPECT statement, those in subscripts and reference modifiers included | 30,000 |
| Formal parameters of one program or function, and so the arguments of one reference to a user function | 8,000 |
| Formal parameters of one method, and so the arguments of one INVOKE of it | 2,500 |
| Statements, conditions, expressions and signs nested inside each other | 4,000 |

Every operator between two operands counts as one: the arithmetic operators, `AND`, `OR` and `XOR`, and the boolean
operators, each shift among them.

Each pair of parentheses round an expression or a condition is one level of nesting, and so is each statement that is
written inside another one, such as an IF inside an IF or an ELSE IF. A sign before a parenthesis is a level of its own.

A source that passes a limit is refused with [COBOL9743](../../reference/diagnostics/cobol9743/), which names the limit
and the place where it is passed. The compiler reads nothing after that place: it reports the syntax errors before it, and the
other errors of the source when this one is gone.

To stay below a limit, divide the statement. A sum of 20,000 terms is three COMPUTE statements that each add to one
item; nested statements go into a paragraph that is performed; thousands
of arguments become one group with an item for each. An expression of thousands of operators also compiles
slowly, so dividing it is worthwhile before the limit is reached.
