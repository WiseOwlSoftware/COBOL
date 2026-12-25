      *>--- conformance-case
      *> id: call_by_reference_variable_subscript_of_no_bit_item
      *> rules: [2002-SR-14.8.4.2-6, 2014-SR-14.9.4.2-6, SR-14.9.4.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR6 (§2014:14.9.4.2 SR6, §2002:14.8.4.2 SR6)
      *> binds "an identifier-2 that is a bit data item". The operands
      *> here are alphanumeric, so a data item, alone or in an
      *> expression, is their subscript or their leftmost position. The
      *> called program writes over what it is given, which shows that
      *> each is passed by reference. A compiler that restricts every
      *> identifier-2 refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLVARSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 2.
       01 T.
          05 XT PIC X(2) OCCURS 3.
       01 X PIC X(6) VALUE "UVWXYZ".
       PROCEDURE DIVISION.
       MAIN.
           MOVE "AABBCC" TO T
           CALL "CALLVARSUBS" USING BY REFERENCE XT (I)
           DISPLAY T
           CALL "CALLVARSUBS" USING XT (I + 1)
           DISPLAY T
           CALL "CALLVARSUBS" USING BY REFERENCE X (I:2)
           DISPLAY X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLVARSUBS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(2).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "GIVEN " L
           MOVE "**" TO L
           GOBACK.
       END PROGRAM CALLVARSUBS.
       END PROGRAM CALLVARSUB.
