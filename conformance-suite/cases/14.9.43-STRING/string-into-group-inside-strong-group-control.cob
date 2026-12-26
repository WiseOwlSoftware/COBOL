      *>--- conformance-case
      *> id: string-into-group-inside-strong-group-control
      *> rules: [SR-14.9.43.3-6, 2014-SR-14.9.39.2-6,
      *>    2002-SR-14.8.39.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of string-into-group-inside-strong-group: identifier-3
      *> is the elementary item of that group. The strongly-typed group ST
      *> itself is a sending operand, which syntax rule 6 (§2014:14.9.39.2
      *> SR6, §2002:14.8.39.2 SR5) leaves free: its four characters, AB
      *> and two spaces, go to the front of R. Fails if a strongly-typed
      *> group is refused as any operand of STRING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRSGIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST-T TYPEDEF STRONG.
          05 SG.
             10 SA PIC X(4).
       01 ST TYPE ST-T.
       01 R PIC X(6) VALUE "......".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO SA OF ST
           STRING "AB" DELIMITED BY SIZE INTO SA OF ST
           DISPLAY SA OF ST
           STRING ST DELIMITED BY SIZE INTO R
           DISPLAY R
           STOP RUN.
