      *>--- conformance-case
      *> id: send_to_national_literal
      *> rules: [SR-14.9.38.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.38.3 SR1: "Literal-1 shall be an alphanumeric or
      *> national literal." The SEND statement names its message server
      *> by a national literal; it is not executed, so no server is
      *> needed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-FLAG PIC X VALUE "N".
       01  W-MSG PIC X(5) VALUE "HELLO".
       01  W-TAG USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W-FLAG = "Y"
               SEND TO N"QUEUE1" FROM W-MSG
                   RETURNING W-TAG
               END-SEND
           END-IF.
           DISPLAY "SEND NOT EXECUTED".
           STOP RUN.
