      *>--- conformance-case
      *> id: 2002-SR-6_2-p5
      *> rules: [2002-SR-6.2-p5, 2014-SR-6.3-p5, SR-6.3.1-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2 p5: "Margin R is immediately to the right of the
      *> rightmost character position of the program-text area. The
      *> rightmost character position of the program-text area is a
      *> fixed position defined by the implementor." §2002:6.2.4: "any
      *> spaces at the end of the fixed-form continued line are part of
      *> the literal", so a literal without its closing quotation mark
      *> runs to margin R. Two literals that open in the same column
      *> have the same length, whatever they hold before the break, and
      *> one that opens four columns later is shorter by four. Neither
      *> result depends on where the implementor puts margin R; it is
      *> at column 72 or later, as every fixed-form program of the
      *> suite assumes. The continued lines are short on purpose: a
      *> compiler that takes the end of the line as the margin gets the
      *> lengths 3 and 7.
      *> The later texts have the same rule: §2014:6.3 p5, §2023:6.3.1
      *> p5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MARGR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L1 PIC 9(4).
       01  L2 PIC 9(4).
       01  L3 PIC 9(4).
       01  D PIC Z(3)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE L1 = FUNCTION LENGTH (                    "AB
      -        "C")
           COMPUTE L2 = FUNCTION LENGTH (                    "ABCDEF
      -        "C")
           COMPUTE L3 = FUNCTION LENGTH (                        "ABCDEF
      -        "C")
           IF L1 = L2
               DISPLAY "SAME MARGIN, SAME LENGTH"
           ELSE
               DISPLAY "THE MARGIN MOVED WITH THE TEXT"
           END-IF
           COMPUTE D = L1 - L3
           DISPLAY "FOUR COLUMNS LATER, SHORTER BY " D
           STOP RUN.
