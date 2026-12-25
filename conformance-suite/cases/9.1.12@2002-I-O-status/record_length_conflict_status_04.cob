      *>--- conformance-case
      *> id: record_length_conflict_status_04
      *> rules: [2002-GR-9.1.12.1-3, 2014-GR-9.1.12.1-3, GR-9.1.13.2-3,
      *>    2002-GR-14.8.29.3-13, 2014-GR-14.9.29.3-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.1 GR3: I-O status 04 is that of a READ statement
      *> that is successful "but the length of the record being
      *> processed does not conform to the fixed file attributes for
      *> that file". WF writes records of 3, 7 and 12 characters. RDF
      *> describes records of 5 to 10 characters, so the first and the
      *> third do not conform and the second does: 04, 00, 04.
      *> "The implementor defines which of the fixed-file attributes are
      *> validated during the execution of the OPEN statement"
      *> (§2002:14.8.26.3 GR8), so a compiler may find the conflict when
      *> RDF is opened: then the OPEN statement gives 39, and the USE
      *> procedure displays the same line. A compiler that finds it at
      *> neither place displays the three statuses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LENCONF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO "LENCONF.DAT" ORGANIZATION IS SEQUENTIAL.
           SELECT RDF ASSIGN TO "LENCONF.DAT" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD WF RECORD IS VARYING IN SIZE FROM 3 TO 12 CHARACTERS.
       01 W3 PIC X(3).
       01 W7 PIC X(7).
       01 W12 PIC X(12).
       FD RDF RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS.
       01 R5 PIC X(5).
       01 R10 PIC X(10).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 S3 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RDF.
       D-P.
           IF ST = "39"
               DISPLAY "LENGTH CONFLICT REPORTED"
           ELSE
               DISPLAY "USE " ST
           END-IF
           STOP RUN.
       END DECLARATIVES.
       M-S SECTION.
       M-P.
           OPEN OUTPUT WF
           MOVE "ABC" TO W3
           WRITE W3
           MOVE "DEFGHIJ" TO W7
           WRITE W7
           MOVE "KLMNOPQRSTUV" TO W12
           WRITE W12
           CLOSE WF
           OPEN INPUT RDF
           READ RDF
           MOVE ST TO S1
           READ RDF
           MOVE ST TO S2
           READ RDF
           MOVE ST TO S3
           IF S1 = "04" AND S2 = "00" AND S3 = "04"
               DISPLAY "LENGTH CONFLICT REPORTED"
           ELSE
               DISPLAY "STATUSES " S1 " " S2 " " S3
           END-IF
           CLOSE RDF
           STOP RUN.
