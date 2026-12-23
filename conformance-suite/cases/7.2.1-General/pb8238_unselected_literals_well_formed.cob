      *>--- conformance-case
      *> id: pb8238_unselected_literals_well_formed
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A control of the pb8238 refusals: alphanumeric,
      *> boolean, and national literals of every format 2002
      *> has, with the separators beside them, are accepted in
      *> the false path of an IF directive (§2002:7.1;
      *> §2014:7.2; §2023:7.2.1). The DISPLAY statement after
      *> it is all the program does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8238H.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
           DISPLAY "A" 'B' "C""D" "E'F" 'G"H' 'I''J'.
           DISPLAY X"41" X'4142' N"A" NX"0041".
           DISPLAY B"1" B"0101" BX"1F" BX'A'.
           DISPLAY "A", "B"; "C".
           DISPLAY FUNCTION LENGTH("A").
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
