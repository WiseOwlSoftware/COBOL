      *>--- conformance-case
      *> id: 2014-GR-14_9_21_3-4
      *> rules: [2014-GR-14.9.21.3-4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.21.3 GR4 (INSPECT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NED PIC NN/NN.
       01 U9N PIC 9(4) USAGE NATIONAL VALUE 1012.
       01 S9N PIC S9(4) USAGE NATIONAL SIGN TRAILING SEPARATE
              VALUE -1012.
       01 XED PIC XX/XX.
       01 SI PIC S9(3) SIGN LEADING SEPARATE VALUE -505.
       01 S5 PIC S9 VALUE -5.
       01 S7 PIC S9 SIGN TRAILING SEPARATE VALUE -7.
       01 C PIC 99 VALUE 0.
       01 X PIC X(5) VALUE "5-5A7".
       PROCEDURE DIVISION.
           MOVE N"ABCD" TO NED.
           INSPECT NED REPLACING ALL N"/" BY N"-".
           DISPLAY "1=" NED.
           INSPECT U9N TALLYING C FOR ALL "1".
           DISPLAY "2=" C.
           INSPECT S9N REPLACING ALL "1" BY "3".
           DISPLAY "3=" S9N.
           MOVE "ABCD" TO XED.
           INSPECT XED REPLACING ALL "/" BY "-".
           DISPLAY "4=" XED.
           MOVE 0 TO C.
           INSPECT SI TALLYING C FOR CHARACTERS.
           DISPLAY "5=" C.
           INSPECT SI REPLACING ALL S5 BY S7.
           DISPLAY "6=" SI.
           MOVE 0 TO C.
           INSPECT X TALLYING C FOR CHARACTERS BEFORE S7.
           DISPLAY "7=" C.
           INSPECT X CONVERTING S5 TO S7.
           DISPLAY "8=" X.
           STOP RUN.
