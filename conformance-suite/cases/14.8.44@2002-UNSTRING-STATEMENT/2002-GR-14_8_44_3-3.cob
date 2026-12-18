      *>--- conformance-case
      *> id: 2002-GR-14_8_44_3-3
      *> rules: [2002-GR-14.8.44.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.3 GR3 (UNSTRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSDLM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(11) VALUE "AB,CD;EF,GH".
       01 DLM PIC X VALUE ";".
       01 F1 PIC X(5).
       01 F2 PIC X(5).
       01 F3 PIC X(5).
       01 F4 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING SRC DELIMITED BY "," OR DLM
               INTO F1 F2 F3 F4
           END-UNSTRING
           DISPLAY "[" F1 "][" F2 "][" F3 "][" F4 "]"
           MOVE SPACES TO F1 F2
           UNSTRING SRC DELIMITED BY DLM
               INTO F1 F2
           END-UNSTRING
           DISPLAY "[" F1 "][" F2 "]"
           STOP RUN.
