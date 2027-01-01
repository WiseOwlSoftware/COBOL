---
title: Screens
description: The SCREEN SECTION, ACCEPT and DISPLAY of a screen, the keys an operator has, the CRT status values, and how a screen program runs on a terminal, through a pipe and under a .NET host.
sidebar:
  order: 13
---

Wise Owl COBOL provides screen handling whole: the SCREEN SECTION and every clause of a screen description entry, the
screen formats of ACCEPT and DISPLAY, `SET screen-name ATTRIBUTE`, the `CURSOR` and `CRT STATUS` clauses of the
SPECIAL-NAMES paragraph and the EC-SCREEN exception conditions. It is the optional module of ISO/IEC 1989:2023
Annex A.4.2 and of ISO/IEC 1989:2014 Annex A.4.1, and the processor-dependent screen facility of ISO/IEC 1989:2002
Annex B.3 item 1; the conformance statement claims it at `--std 2002`, `--std 2014` and `--std 2023` (section 5, A.4.2).
At `--std 85` the constructs are language of a later edition and the compiler refuses them.

## A first screen

```cobol title="orders.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDERS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS KEY-STATUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KEY-STATUS    PIC X(4).
       01  CUSTOMER      PIC X(20) VALUE SPACES.
       01  QUANTITY      PIC 9(3) VALUE 1.
       SCREEN SECTION.
       01  ORDER-SCREEN.
           05  BLANK SCREEN.
           05  LINE 2 COLUMN 5 VALUE "Customer:".
           05  LINE 2 COLUMN 16 PIC X(20) USING CUSTOMER.
           05  LINE 4 COLUMN 5 VALUE "Quantity:".
           05  LINE 4 COLUMN 16 PIC ZZ9 USING QUANTITY.
       PROCEDURE DIVISION.
           DISPLAY ORDER-SCREEN
           ACCEPT ORDER-SCREEN
               ON EXCEPTION DISPLAY "Ended with status " KEY-STATUS
               NOT ON EXCEPTION DISPLAY "Order for " CUSTOMER
           END-ACCEPT
           STOP RUN.
```

`DISPLAY ORDER-SCREEN` clears the screen and draws the two labels and the two fields. `ACCEPT ORDER-SCREEN` puts the
cursor in the first field and lets the operator type. The Enter key ends the ACCEPT, moves each field to its data item and
runs the NOT ON EXCEPTION phrase. A function key ends it too, and runs the ON EXCEPTION phrase.

When the operator types `SMITH` and presses Enter, the program then displays:

```text title="Output"
Order for SMITH
```

## The keys

| Key | What it does |
|---|---|
| a character | It replaces the character at the cursor, or is inserted before it in insert mode, and the cursor moves right. At the last position of a field the cursor stays, unless the field has the AUTO clause: then it moves to the next input field, and after the last input field the ACCEPT ends as if Enter were pressed. A character the field's category does not allow is refused. In a field with the SECURE clause the character is stored and not shown, and the cursor moves. |
| Left, Right | One position within the field. At the edge of the field, the last position of the previous input field or the first position of the next. |
| Home, End | The first position of the field; the position after its last character that is not a space. |
| Tab, Down | The first position of the next input field, in the order the screen items are declared. After the last field comes the first. |
| Shift+Tab, Up | The previous input field. Before the first field comes the last. |
| Backspace, Delete | Removes the character before the cursor, or the one at the cursor. The rest of the field moves left. A character outside the basic plane, which takes two positions, is removed whole. |
| Insert | Switches between replacing and inserting. An ACCEPT starts replacing. |
| Enter | Ends the ACCEPT with CRT status `0000`. |
| F1 to F24 | End the ACCEPT with CRT status `1001` to `1024`. |
| Page Up, Page Down, Escape | End the ACCEPT with CRT status `2001`, `2002` and `2005`. |

Any other key is refused. A refused key sounds the audio tone, and it neither moves the cursor nor ends the ACCEPT. It
leaves the field as it is, with one exception: a character typed at the last position of a field with the AUTO clause stays
in the field also when the move to the next field, or the end of the ACCEPT, is refused, because the clause moves the
cursor when the last position "has data entered into it" (ISO/IEC 1989:2023 clause 13.18.3.3).

Every function key is always enabled. There is no way to disable one.

The FULL and REQUIRED clauses act on a field once the cursor has entered it. Enter is refused while a FULL field is
partly filled: an alphanumeric or national field must hold spaces only, or a character other than a space in both its
first and its last position, and a numeric field must be zero or have no suppressed leading zero. Enter, and every key
that would move the cursor to another field, is refused while a REQUIRED field is empty: an alphanumeric or national field
must hold a character other than a space, a numeric or boolean field a value other than zero. A field with both clauses
must be filled entirely. What a FROM or USING clause put in the field counts. A function key ends the ACCEPT whatever these
clauses say (ISO/IEC 1989:2023 clauses 13.18.26.3 and 13.18.47.3).

## Numeric fields

A numeric screen item appears on the screen in the form that the NUMVAL function reads: its digits, a decimal separator
before the decimal places when the PICTURE has any, and a minus sign in front when the value is negative. The form stands
at the right of the field. `PIC 9(3)` holding 7 appears as `007`, `PIC 9(3)V99` holding 12.5 as `12.50`, and `PIC S9(3)`
holding -7 as `-07`.

The operator types a number the same way: `12.5` or `-3`. When the ACCEPT ends, the program's data item receives the value
of what stands in the field, as `FUNCTION NUMVAL` gives it. With `DECIMAL-POINT IS COMMA` the separator is the comma.

The field has the character positions of the PICTURE and no more. The separator and the sign need a position each, so
a `PIC 9(3)V99` field cannot show 123.45 and a `PIC S9(3)` field cannot show -123. Leading zeros are dropped as far as
the number needs to fit; a value that still does not fit appears as asterisks in every position. No value is lost: a
field the operator does not change gives its data item the value it had. The compiler warns of an item whose field
cannot show every value of its PICTURE. Give such an item a numeric-edited PICTURE (`PIC ZZ9.99`, `PIC -ZZ9`), a `SIGN
IS LEADING SEPARATE` clause, or more integer positions.

A numeric-edited screen item appears as its edited characters, and what the operator leaves in the field is read as
`FUNCTION NUMVAL-C` reads it.

While the cursor is in a field the operator has changed, a key that would leave the field or end the ACCEPT is refused
until the field holds a number. This is the determination for Annex A.1 item 4 in the conformance statement; items 1, 3,
45 and 91 are the determinations for the conversion of data, overlapping fields, the cursor keys and the function keys.

## The CRT status

The data item of the `CRT STATUS` clause has four characters. Every ACCEPT of a screen sets it before the ON EXCEPTION
or NOT ON EXCEPTION phrase runs.

| CRT status | Meaning | Phrase that runs |
|---|---|---|
| `0000` | The operator pressed Enter, or typed the last character of the last field and that field has the AUTO clause. | NOT ON EXCEPTION |
| `1001` to `1024` | The operator pressed F1 to F24. | ON EXCEPTION |
| `2001`, `2002`, `2005` | The operator pressed Page Up, Page Down or Escape. | ON EXCEPTION |
| `8000` | No input item of the screen is at a position the terminal has. | ON EXCEPTION |
| `8001` | The input ended while a field held data that is not consistent with its PICTURE. The other fields were moved to their data items. | ON EXCEPTION |
| `9001` | The ACCEPT had no keyboard, or its input ended before a key that ends an ACCEPT. | ON EXCEPTION |
| `9002` | The terminal does not show the screen: it could not be put in screen mode, or its device failed while the ACCEPT showed the screen (a closed pipe, a console that is gone). Nothing is moved to the data items. | ON EXCEPTION |

The data item of the `CURSOR` clause holds a line and a column, three digits each. An ACCEPT puts the cursor there when
it starts, if that position is in an input field, and stores the cursor's position there when it ends. After `8000`,
`9001` and `9002`, and when the cursor stands beyond line or column 999, the item keeps its value.

## Position and size

An item at a line the terminal does not have takes no part in the statement, and neither does an item whose first
character is beyond the last column. An entry with only a `BLANK`, `ERASE` or `BELL` clause has no character, so it
acts even when it follows a field that fills its line. An item that runs past the end of its line is cut there. Each
case is an EC-SCREEN exception condition, which exists when checking for it is on (`>>TURN EC-SCREEN CHECKING ON`);
with checking on, a DISPLAY of a screen that meets one runs its ON EXCEPTION phrase after everything else is drawn.

A DISPLAY or an ACCEPT that names one item of a screen, or one group, shows it where it stands in the whole screen, and
processes no other item: the position of an item it does not name causes no exception condition, and the data items of the
other LINE and COLUMN clauses are read only when the position of the named item counts from them, as `COLUMN PLUS 2`
counts from the item before it. The name of an item inside an entry with the OCCURS clause stands for the item in every
occurrence. An item with a TO phrase and no FROM, USING or VALUE phrase is an item of ACCEPT, so its position causes no
exception condition in a DISPLAY.

The size of the terminal is the size of its window when the statement starts. When the window changes during an ACCEPT,
the screen is drawn again in the new size, and the items stay where the statement put them.

## Running without a terminal

A screen program runs wherever its output and input go.

| Standard output | Standard input | The screen | The keys |
|---|---|---|---|
| a terminal | a terminal | drawn on the terminal | the keyboard |
| a terminal | a file or a pipe | drawn on the terminal | the characters of the input, as a key stream |
| a file or a pipe | either | kept in memory; nothing of it is written | the characters of the input, as a key stream |

With standard output redirected, the output holds what the program writes with DISPLAY statements that name no screen,
and nothing else. The size of the screen is then 24 lines by 80 columns.

In a key stream a line end is the Enter key and a tab character is the Tab key. The other keys are the control sequences
an xterm or VT220 terminal sends: `ESC O P` or `ESC [ 1 1 ~` is F1, `ESC [ A` is Up, `ESC [ Z` is Shift+Tab, `ESC [ 5 ~` is
Page Up. An escape character followed by anything else is the Escape key, and the character after it is the first of what
the program reads next, with an ACCEPT of a screen or without one. So

```
printf 'SMITH\t12\n' | dotnet orders.dll
```

types `SMITH` into the first field, presses Tab, types `12` and presses Enter. The keys replace what the field shows, as they
do at the keyboard: `QUANTITY` is shown as `  1`, so `12` typed over it gives 121. To enter 12, type a space first
(`SMITH\t 12\n`) or remove the old characters with Delete. When the input ends before a key that ends
the ACCEPT, the ACCEPT ends with CRT status `9001`. No ACCEPT of a screen waits for a device that is not there.

A run unit that a .NET program hosts has no terminal: a DISPLAY of a screen draws nothing and an ACCEPT of a screen
ends with `9001`. The host may assign the run unit a terminal of its own, through the run unit's `Terminal` property.
When that is a `StreamTerminal` over the host's `Console.Out`, a DISPLAY that names no screen writes on the screen;
over any other writer the screen is a device of its own, and such a DISPLAY goes to the host's `Console.Out`. A run
unit that is started while another one shows a screen (a program in screen mode calls .NET code that runs
`RunUnit.Run`) has the same terminal and draws on the same screen; the terminal leaves screen mode when the last of
them ends.

Three environment variables change this; [Environment variables](../environment-variables/#screens) lists their values.

| Variable | Use |
|---|---|
| `WISEOWL_COBOL_TERMINAL` | `vt` writes the control sequences to standard output whatever it is, for `tee`, `script` or a remote shell without a terminal. `none` gives the program no screen and no keyboard. |
| `WISEOWL_COBOL_TERMINAL_SIZE` | The size of the screen when no terminal reports one, as `<lines>x<columns>`. |
| `WISEOWL_COBOL_SCREEN_DUMP` | A file. After every DISPLAY and ACCEPT of a screen the program appends the screen to it as text, so a test can compare what was shown. |

## DISPLAY and ACCEPT without a screen-name

Before the first screen statement, a DISPLAY writes a line to standard output and an ACCEPT reads a line from standard
input, as in a program with no screens. Once a screen is shown on a terminal, or on standard output with
`WISEOWL_COBOL_TERMINAL=vt`, a DISPLAY that names no screen writes at the cursor, and the screen scrolls at its last
line. The text is part of the screen: a later `BLANK SCREEN` or `ERASE` clears it. An ACCEPT that names no screen
reads from the cursor to the end of the line when the keys come from the keyboard, and the next line of standard input
when it is a file or a pipe. A DISPLAY UPON a mnemonic-name of the device `SYSERR` still goes to standard error. When standard error is the
terminal too, the text is written at the cursor like the text of any other DISPLAY, and the screen scrolls at its last
line.

When the program ends, its last screen stays visible and the cursor stands below it.

## DISPLAY and ACCEPT at a position

Programs written for Micro Focus and GnuCOBOL often have no SCREEN SECTION. They say in each statement where the text goes. Wise Owl COBOL accepts these statements at
every edition, as an extension, and runs them on the same screen, with the same keys and the same CRT status:

```cobol title="ask.cob" edition=85 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CUSTOMER    PIC X(20).
       01  QUANTITY    PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "ORDER" AT 0130 WITH BLANK SCREEN HIGHLIGHT.
           DISPLAY "CUSTOMER:" LINE 3 COLUMN 1.
           DISPLAY (4, 1) "QUANTITY:".
           ACCEPT CUSTOMER LINE 3 COLUMN 11.
           ACCEPT QUANTITY AT 0411 WITH UPDATE AUTO.
           DISPLAY "THANK YOU" AT 0601 FOREGROUND-COLOR 2.
           STOP RUN.
```

| Written | Meaning |
|---|---|
| `AT 0510`, `AT 005010`, `AT ITEM` | two digits, or three, for the line and as many for the column |
| `LINE 5 COLUMN 10`, `(5, 10)` before the operand | the same; either phrase may stand alone, and the other is then 1 |
| no position | DISPLAY goes on where the text before it ended |
| `HIGHLIGHT`, `LOWLIGHT`, `REVERSE-VIDEO`, `BLINK`, `UNDERLINE`, `BELL`, `FOREGROUND-COLOR n`, `BACKGROUND-COLOR n` | the attributes of this operand |
| `BLANK SCREEN`, `BLANK LINE`, `ERASE EOL`, `ERASE EOS` | clears before the operand is shown; `DISPLAY ERASE` clears from the cursor to the end of the screen |
| `UPDATE` | an ACCEPT shows the item's value to change; without it the field is empty, and Enter alone gives spaces or 0 |
| `AUTO`, `SECURE`, `FULL`, `REQUIRED` | as in a screen description |

A DISPLAY with none of these writes a line, as always. With standard output redirected nothing of such a statement is written; the table in
[Running without a terminal](#running-without-a-terminal) holds for them too. If a program should write to a file or a pipe, take the positions out of its DISPLAY statements. A position that is none, such as `AT 510`,
is [COBOL9851](../../reference/diagnostics/cobol9851/). `TIMEOUT`, `UPPER`, `LOWER`, `SIZE`, `COLOR` and `PROMPT CHARACTER` are not supported.

## Colors and attributes

HIGHLIGHT, LOWLIGHT, BLINK, UNDERLINE and REVERSE-VIDEO are sent to the terminal as its bold, faint, blinking, underlined
and reversed renditions. What a terminal shows for each is the terminal's own; many show BLINK as steady text.

| Color number | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| Color | black | blue | green | cyan | red | magenta | brown or yellow | white |

An item with no color clause, or with a color number outside 0 to 7, has the default color of the screen: the color of
the last `BLANK SCREEN` item that has a color clause, and otherwise the terminal's own default. When the environment variable
`NO_COLOR` is set, or `TERM` is `dumb`, the program sends no colors and keeps the other attributes.

A character of East Asian width takes two cells of a terminal and one position of a screen item. Each field starts at
its own column, so the fields after such a character are where the program put them.
