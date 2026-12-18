      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-2
      *> rules: [2002-GR-A.2.6.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR2 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Can any program the 2002 standard defines observe where SEND
      *> places a message on a variable-length device, so that this rule
      *> decides some DISPLAYed output, given the device and MCS are
      *> implementor-defined? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDVAR.
      * The SEND statement and its communication devices cannot
      * be run portably, so this program models the rule: in a
      * variable-length device buffer, each message segment
      * begins on the next available character position.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DEVICE-BUF      PIC X(30) VALUE SPACES.
       01  NEXT-POS        PIC 99    VALUE 1.
       01  SEG-1           PIC X(5)  VALUE "HELLO".
       01  SEG-2           PIC X(6)  VALUE "WORLD!".
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING SEG-1 DELIMITED BY SIZE
               INTO DEVICE-BUF WITH POINTER NEXT-POS
           END-STRING
           DISPLAY NEXT-POS
           STRING SEG-2 DELIMITED BY SIZE
               INTO DEVICE-BUF WITH POINTER NEXT-POS
           END-STRING
           DISPLAY NEXT-POS
           DISPLAY DEVICE-BUF(1:NEXT-POS - 1)
           STOP RUN.
