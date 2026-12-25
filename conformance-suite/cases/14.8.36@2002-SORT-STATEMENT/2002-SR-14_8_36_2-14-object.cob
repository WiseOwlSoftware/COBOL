      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-14-object
      *> rules: [2002-SR-14.8.36.2-14, 2014-SR-14.9.36.2-14,
      *>    SR-14.9.40.3-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-14_8_36_2-14-object-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.36.2 SR14 c): "Key data items shall not be of class
      *> boolean, object, or pointer." The key P is of class object; it is
      *> elementary under a STRONG type declaration, which §2002:13.16.58.2
      *> SR13 requires of a pointer or object below level 1, so no other rule
      *> refuses the entry. WiseOwl refuses the SORT with COBOL1757. The
      *> control is 2002-SR-14_8_36_2-14-key-control, the same program with
      *> the key K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6S14O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 ELEM OCCURS 3 TIMES.
             10 P USAGE OBJECT REFERENCE.
             10 K PIC 9.
       01 TBL TYPE TT.
       PROCEDURE DIVISION.
           MOVE 3 TO K (1) MOVE 1 TO K (2) MOVE 2 TO K (3)
<<         SORT ELEM ON ASCENDING KEY P.
           DISPLAY "DONE".
           STOP RUN.
