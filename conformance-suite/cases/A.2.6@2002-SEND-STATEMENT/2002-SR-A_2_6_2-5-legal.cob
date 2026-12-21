      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-5-legal
      *> rules: [2002-SR-A.2.6.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.2 SR5 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> SR5: mnemonic-name-1 'is associated with a feature-name
      *> specified by the implementor'; the test never uses SEND, and it
      *> DISPLAYs unedited numeric WS-CNT; what the text leaves to the
      *> implementor, which this test does not show: 'the name is
      *> associated with a feature-name specified by the implementor'
      *> leaves the feature-name open, and GR15c leaves positioning to
      *> 'rules specified by the implementor'. SEND is in the optional
      *> communication facility of Annex A; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The digits are listed: THRU takes the characters contiguous in
      *> the native character set (§2002:12.2.6.3 GR12), whose order is
      *> the implementor's, and the text does not make the digits
      *> contiguous there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS DIGITS-ONLY IS "0" "1" "2" "3" "4" "5" "6" "7" "8" "9".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LINE PIC X(5) VALUE "12345".
       01 WS-CNT  PIC 9 VALUE 0.
       01 WS-ED   PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-LINE IS DIGITS-ONLY
               DISPLAY "NO MNEMONIC USED"
           END-IF
           ADD 1 TO WS-CNT
           MOVE WS-CNT TO WS-ED
           DISPLAY "COUNT " WS-ED
           STOP RUN.
