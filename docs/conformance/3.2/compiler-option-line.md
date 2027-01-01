---
cells: ["`compiler-option-line`", "a `CBL` or `PROCESS` line before the IDENTIFICATION DIVISION of a compilation unit: the options are ignored, with one warning (COBOL9842). No word is reserved", "IBM Enterprise COBOL", "flagged", "the options of the command line"]
---
**No option of the line governs this compiler.** The warning names first the options that can change what a correct
program does or how it is read (such as TRUNC, ARITH, NUMPROC, APOST, NSYMBOL, INTDATE and CURRENCY, and any option not
known here), so that the programmer can check what the program relies on, and then those known to change nothing, which
concern the listing, the object program or debugging. A line
whose rest is no list of options is not one of these lines and is refused. The line may begin in any position, and a line
of the program whose sequence area holds CBL is that line.
