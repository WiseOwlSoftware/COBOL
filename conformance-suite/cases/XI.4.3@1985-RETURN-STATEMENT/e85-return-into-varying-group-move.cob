      *>--- conformance-case
      *> id: e85-return-into-varying-group-move
      *> rules: [1985-GR-XI.4.3.4-6, 1985-GR-XI.4.3.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.3.4 GR6b: "The size of the current record is
      *> determined by rules specified for the RECORD clause. If the
      *> file description entry contains a RECORD IS VARYING clause,
      *> the implied move is a group move. The implied MOVE statement
      *> does not occur if the execution of the RETURN statement was
      *> unsuccessful." The record of S1 is elementary and W is
      *> alphanumeric edited: a group move puts the characters in W
      *> without its insertion characters; a move of the elementary
      *> item shows BC DE F. At the end W keeps the K it holds. S2
      *> returns a record of 5 characters and then one of 3: V gets
      *> those 3 and spaces; a move of the whole record area leaves
      *> other characters there.
      *> The entry of S3 has no RECORD clause, so its implied move
      *> follows the rules of the MOVE statement: 01234 goes to the
      *> numeric item N aligned at the decimal point, 001234. A group
      *> move leaves 01234 and a space. S3 has one record description,
      *> an elementary one, so the INTO phrase may name an elementary
      *> numeric item (§1985:XI.4.3.4 GR5a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85C34.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "E85C34A.DAT".
           SELECT S2 ASSIGN TO "E85C34B.DAT".
           SELECT S3 ASSIGN TO "E85C34C.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  S1
               RECORD IS VARYING IN SIZE FROM 5 TO 8 CHARACTERS
               DEPENDING ON L1.
       01  R1 PIC X(5).
       SD  S2
               RECORD IS VARYING IN SIZE FROM 3 TO 5 CHARACTERS
               DEPENDING ON L2.
       01  R2.
           05 K2 PIC X(3).
           05 V2 PIC X(2).
       SD  S3.
       01  R3 PIC X(5).
       WORKING-STORAGE SECTION.
       01  L1 PIC 9.
       01  L2 PIC 9.
       01  W PIC XXBXXBXX.
       01  V PIC X(7).
       01  N PIC 9(6).
       01  NX REDEFINES N PIC X(6).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT S1 ON ASCENDING KEY R1
               INPUT PROCEDURE IS IN-1
               OUTPUT PROCEDURE IS OUT-1.
           SORT S2 ON DESCENDING KEY K2
               INPUT PROCEDURE IS IN-2
               OUTPUT PROCEDURE IS OUT-2.
           SORT S3 ON ASCENDING KEY R3
               INPUT PROCEDURE IS IN-3
               OUTPUT PROCEDURE IS OUT-3.
           STOP RUN.
       IN-1 SECTION.
       I1.
           MOVE 5 TO L1.
           MOVE "BCDEF" TO R1.
           RELEASE R1.
       OUT-1 SECTION.
       O1.
           RETURN S1 INTO W AT END DISPLAY "EARLY END".
           DISPLAY "(" W ")".
           MOVE "KKKKKK" TO W.
           RETURN S1 INTO W AT END DISPLAY "AT END".
           DISPLAY "(" W ")".
       IN-2 SECTION.
       J1.
           MOVE 3 TO L2.
           MOVE "ABC" TO R2.
           RELEASE R2.
           MOVE 5 TO L2.
           MOVE "XYZ12" TO R2.
           RELEASE R2.
       OUT-2 SECTION.
       P1.
           RETURN S2 INTO V AT END DISPLAY "EARLY END".
           DISPLAY "(" V ")".
           RETURN S2 INTO V AT END DISPLAY "EARLY END".
           DISPLAY "(" V ")".
       IN-3 SECTION.
       K1.
           MOVE "01234" TO R3.
           RELEASE R3.
       OUT-3 SECTION.
       Q1.
           RETURN S3 INTO N AT END DISPLAY "EARLY END".
           DISPLAY "(" NX ")".
