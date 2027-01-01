---
cells: ["`set-option-line`", "a `$SET` line of compiler options, in a source text or a library text: `SOURCEFORMAT` acts, the other options are ignored, with one warning (COBOL9842)", "Micro Focus", "flagged", "`>>SOURCE FORMAT` for the reference format (§2023:7.3.24, COBOL-2002); none for the other options"]
---
**`$SET SOURCEFORMAT"FREE"` and `$SET SOURCEFORMAT"FIXED"` act as the SOURCE FORMAT directive does**, for the lines after them, at every edition, also with the value in parentheses. The reference format VARIABLE of Micro
Focus is not supported: the text is read as before the line, so in fixed form what stands after column 72 is ignored, and the warning names the option.

No other option governs this compiler. The warning names first the options that can change what a correct program does or how it is read (such as DIALECT, NOTRUNC, IBMCOMP, SIGN, ASSIGN, CONSTANT and ILUSING, and any option not
known here), so that the programmer can check what the program relies on, and then those known to change nothing. The line begins in any column, or in the indicator area behind a sequence number, and lists its options in the form `NAME`,
`NAME"value"` or `NAME(value)`; any other line that begins with `$` is refused, the conditional lines `$IF`, `$ELSE` and `$END` among them. A fixed-form line of the program whose sequence area holds the characters `$SET` is that line. A
line with `$SET` in positions 1 to 4 and a space, `*`, `/`, `-` or `D` in position 7 is therefore an option line only before the first word of the source text, or with an option whose value stands against its name (`ASSIGN"DYNAMIC"`).
