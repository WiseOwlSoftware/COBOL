      *>--- conformance-case
      *> id: SR-14_8_3_2-p2-same-type
      *> rules: [SR-14.8.3.2-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.2 (SR-14.8.3.2-p2): "If either of the operands
      *> is a strongly-typed group item, both shall be of the same
      *> type."
      *> The same strong type on both sides is accepted and carries
      *> the value: good.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-A IS TYPEDEF STRONG.
          05 SA PIC X(4).
       01 T-B IS TYPEDEF STRONG.
          05 SA PIC X(4).
       01 A1 TYPE T-A.
       PROCEDURE DIVISION.
       M-P.
           CALL "SV1" AS NESTED RETURNING A1
           DISPLAY SA OF A1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SV1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-A IS TYPEDEF STRONG.
          05 SA PIC X(4).
       LINKAGE SECTION.
       01 L TYPE T-A.
       PROCEDURE DIVISION RETURNING L.
       S-P.
           MOVE "good" TO SA OF L GOBACK.
       END PROGRAM SV1.
       END PROGRAM STRV.
