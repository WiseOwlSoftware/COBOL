      *>--- conformance-case
      *> id: 2002-SR-14_8_44_2-8
      *> rules: [2002-SR-14.8.44.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.2 SR8 (UNSTRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC X(11) VALUE "ABC,DEF,GHI".
       01 WS-A PIC X(3) VALUE SPACES.
       01 WS-B PIC X(3) VALUE SPACES.
       01 WS-C PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
           UNSTRING WS-SRC DELIMITED BY ","
               INTO WS-A WS-B WS-C
           END-UNSTRING
           DISPLAY WS-A
           DISPLAY WS-B
           DISPLAY WS-C
           DISPLAY WS-SRC
           STOP RUN.
