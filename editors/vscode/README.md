# Wise Owl COBOL for Visual Studio Code

Syntax coloring for standard COBOL source: the editions of 1985, 2002, 2014 and 2023, in fixed and free form, in files named
`.cob`, `.cbl`, `.cobol` and `.cpy`. The extension holds no program: it is a grammar, whose word lists come from the tables
of the Wise Owl COBOL compiler, and a language configuration.

The compiler brings the extension with it:

```bash
cobol vscode install
cobol vscode uninstall
```

## Fixed and free form

Neither form needs a setting. The first line that is not blank decides, and `>>SOURCE FORMAT IS FREE` or
`>>SOURCE FORMAT IS FIXED` decides from its own line on. A line that begins with a sequence number or six spaces is taken for
fixed form. In a free-form file whose first line is indented by seven columns or more, the text up to column 6 is colored as a
sequence area until the first line that cannot be of fixed form. Every line can be of free form, so a fixed-form file whose first
line has neither a sequence number nor six spaces stays in free form's colors; `>>SOURCE FORMAT IS FIXED` as its first line corrects it.

## Limits

- The coloring takes one line at a time and does not know the edition or the compiler's options. A word that is reserved in
  one edition only is colored as a keyword everywhere, a debugging line (`D` in column 7) as program text, and so is the text
  of an `EXEC` block.
- `PICTURE` or `FUNCTION` at the end of a line does not reach the word on the next line.
- A function that a `REPOSITORY` paragraph lets a program name without the word `FUNCTION` is colored as a data name.
- A paragraph whose name is all digits is colored as a number where a statement names it.
- *Toggle Line Comment* writes `*>` at the first text of a line. That is a comment in every edition from 2002 on, and in fixed
  form only where columns 1 to 6 hold no sequence number.
- Sections of a file fold by indentation, and between `*> #region` and `*> #endregion`.

Another COBOL extension that is installed too competes for the same files, and Visual Studio Code lets one of them win.
