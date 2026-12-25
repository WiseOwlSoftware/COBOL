      *>--- conformance-case
      *> id: accept_dynamic_length_line_as_entered
      *> rules: [DOC-A.1-5, 2014-DOC-A.1-5, GR-14.9.1.4-4,
      *>    2014-GR-14.9.1.3-4]
      *> accept: {from: 2014}
      *> requires: [A.4.5, A.4.4]
      *> source-format: fixed
      *> stdin: accept_dynamic_length_line_as_entered.in
      *>---
      *> §2023:14.9.1.4 GR2: "The implementor shall define, for each
      *> device, the size of a data transfer." WiseOwl COBOL's choice
      *> for a receiver of dynamic length is one line as entered, with
      *> no padding (docs/conformance/7/DOC-A.1-5.md); D-DL2 has what
      *> the item then holds. Each item has a maximum below 80.
      *>  - E is empty and takes a line of 3 with the length 3.
      *>  - An empty line gives E, which has a content, the length 0.
      *>  - A line of 11 is above the maximum of 10: E is empty, so
      *>    "all the characters of the transferred data are ignored"
      *>    (GR4 b). A line of 10 fills E, and then the line of 11
      *>    leaves its leftmost 10 there.
      *>  - Blanks at the end of a line are characters of the line.
      *>  - N counts national characters against its maximum of 4: a
      *>    line of 2, then one of 6. LENGTH gives twice the number.
      *>  - T (1), T (2): elements of a dynamic-capacity table; the
      *>    ACCEPT itself makes the second one.
      *>  - X has a fixed size and is filled with spaces.
      *>  - At the end of the input E gets the length 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACDYNLIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC X DYNAMIC LENGTH LIMIT 10.
       01 N PIC N DYNAMIC LENGTH LIMIT 4.
       01 G.
          05 R OCCURS DYNAMIC CAPACITY IN CAP FROM 1 TO 5.
             10 T PIC X DYNAMIC LENGTH LIMIT 10.
       01 X PIC X(5).
       01 L PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT E
           PERFORM SHOW-E
           ACCEPT E
           PERFORM SHOW-E
           ACCEPT E
           PERFORM SHOW-E
           ACCEPT E
           PERFORM SHOW-E
           ACCEPT E
           PERFORM SHOW-E
           ACCEPT E
           PERFORM SHOW-E
           ACCEPT N
           MOVE FUNCTION LENGTH (N) TO L
           DISPLAY "N [" FUNCTION DISPLAY-OF (N) "]" L
           ACCEPT N
           MOVE FUNCTION LENGTH (N) TO L
           DISPLAY "N [" FUNCTION DISPLAY-OF (N) "]" L
           ACCEPT T (1)
           ACCEPT T (2)
           MOVE FUNCTION LENGTH (T (1)) TO L
           DISPLAY "T1 [" T (1) "]" L
           MOVE FUNCTION LENGTH (T (2)) TO L
           DISPLAY "T2 [" T (2) "]" L
           ACCEPT X
           DISPLAY "X [" X "]"
           MOVE "full" TO E
           ACCEPT E
           PERFORM SHOW-E
           STOP RUN.
       SHOW-E.
           MOVE FUNCTION LENGTH (E) TO L
           DISPLAY "E [" E "]" L.
