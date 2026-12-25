      *>--- conformance-case
      *> id: r85-merge-key-qualified-in-the-second-record
      *> rules: [1985-SR-XI.4.1.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.3 SR4 b: "Key data-names may be qualified." d: "If
      *> file-name-1 has more than one record description, the data items
      *> identified by key data-names need be described in only one of
      *> the record descriptions. The same character positions referenced
      *> by a key data-name in one record description entry are taken as
      *> the key in all records of the file."
      *> KY names an item of the second record of SW, positions 2 and 3,
      *> and an item of the file IN-1, so the reference is qualified.
      *> IN-1 and IN-2 are each in the order of positions 2 and 3. The
      *> merged file is c10, b20, a30, d40; on the whole record, or on
      *> the first position, a30 would come before c10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7EMKQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "R7EMKQS".
           SELECT IN-1 ASSIGN TO "R7EMKQA".
           SELECT IN-2 ASSIGN TO "R7EMKQB".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SW-A PIC X(3).
       01  SW-B.
           05  FILLER PIC X.
           05  KY PIC X(2).
       FD  IN-1.
       01  IN-1-REC.
           05  FILLER PIC X.
           05  KY PIC X(2).
       FD  IN-2.
       01  IN-2-REC PIC X(3).
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       P1.
           OPEN OUTPUT IN-1 IN-2.
           MOVE "c10" TO IN-1-REC.
           WRITE IN-1-REC.
           MOVE "a30" TO IN-1-REC.
           WRITE IN-1-REC.
           MOVE "b20" TO IN-2-REC.
           WRITE IN-2-REC.
           MOVE "d40" TO IN-2-REC.
           WRITE IN-2-REC.
           CLOSE IN-1 IN-2.
           MERGE SW ON ASCENDING KEY KY OF SW-B
               USING IN-1 IN-2
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       OUT-S SECTION.
       P1.
           RETURN SW AT END GO TO P2.
           DISPLAY SW-A.
           GO TO P1.
       P2.
           EXIT.
