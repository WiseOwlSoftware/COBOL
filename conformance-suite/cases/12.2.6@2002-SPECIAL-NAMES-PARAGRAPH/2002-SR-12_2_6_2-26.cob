      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-26
      *> rules: [2002-SR-12.2.6.2-26]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR26: "Data-name-2 shall be described in the
      *> working-storage or local-storage section as an alphanumeric
      *> data item 4 characters in length." The legal side: the CRT
      *> STATUS clause names an alphanumeric item of 4 characters,
      *> which holds the first 4 characters of the literal moved to it.
      *> The tests 2002-SR-12_2_6_2-26-2 and 2002-SR-12_2_6_2-26-3 hold
      *> the refusals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT PIC X(4).
       PROCEDURE DIVISION.
           MOVE "ABCDEFG" TO WS-CRT
           DISPLAY WS-CRT
           IF FUNCTION LENGTH(WS-CRT) = 4
               DISPLAY "LEN 4"
           ELSE
               DISPLAY "LEN BAD"
           END-IF
           STOP RUN.
