      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-value-sr15-name-cd
      *> rules: [2002-SR-13.16.61.2-15]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR15 - subscript-1 written as a data-name,
      *> not a literal,
      *> in a record under an output CD.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V15B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 1.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  A.
           05 E PIC X OCCURS 4 VALUE "A" FROM (K).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr16-count-cd
      *> rules: [2002-SR-13.16.61.2-16]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR16 - two subscript-1 for an entry under one
      *> OCCURS,
      *> in a record under an output CD.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V16A.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  A.
           05 E PIC X OCCURS 4 VALUE "A" FROM (1 1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr16-max-cd
      *> rules: [2002-SR-13.16.61.2-16]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR16 - subscript-1 (5) exceeds OCCURS 4, in a
      *> record under
      *> an output CD.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V16B.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  A.
           05 E PIC X OCCURS 4 VALUE "A" FROM (5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr16-max-ws
      *> rules: [2002-SR-13.16.61.2-16]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR16 - subscript-1 (5) exceeds OCCURS 4 in
      *> working-storage.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V16C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05 E PIC X OCCURS 4 VALUE "A" FROM (5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr17-back-cd
      *> rules: [2002-SR-13.16.61.2-17]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR17 - the TO element (2) precedes the FROM
      *> element (3),
      *> in a record under an output CD.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V17A.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  T.
           05 TE PIC X OCCURS 3 VALUE "P" FROM (3) TO (2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr17-back-ws
      *> rules: [2002-SR-13.16.61.2-17]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR17 - in two dimensions, TO (1 2) is the 2nd
      *> element in
      *> subscripted-reference order and FROM (2 1) the 3rd, so the TO
      *> element precedes
      *> the FROM element although subscript-2 of the second dimension
      *> is larger.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V17D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T2.
           05 R OCCURS 3.
              10 C PIC X OCCURS 2 VALUE "A" FROM (2 1) TO (1 2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr17-count-cd
      *> rules: [2002-SR-13.16.61.2-17]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR17 - one subscript-2 for an entry under two
      *> OCCURS clauses,
      *> in a record under an output CD.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V17C.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  T2.
           05 R OCCURS 3.
              10 C PIC X OCCURS 2 VALUE "A" FROM (1 1) TO (2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr17-count-ws
      *> rules: [2002-SR-13.16.61.2-17]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR17 - one subscript-2 for an entry under two
      *> OCCURS clauses,
      *> in working-storage.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V17F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T2.
           05 R OCCURS 3.
              10 C PIC X OCCURS 2 VALUE "A" FROM (1 1) TO (2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr17-max-cd
      *> rules: [2002-SR-13.16.61.2-17]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR17 - subscript-2 (4) exceeds OCCURS 3, in a
      *> record under
      *> an output CD.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V17B.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  T.
           05 TE PIC X OCCURS 3 VALUE "P" FROM (1) TO (4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr17-max-ws
      *> rules: [2002-SR-13.16.61.2-17]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR17 - subscript-2 (4) exceeds OCCURS 3 in
      *> working-storage.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V17E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 TE PIC X OCCURS 3 VALUE "P" FROM (1) TO (4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr18-thru-cd
      *> rules: [2002-SR-13.16.61.2-18]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR18a - "when literal-2 is of a class other
      *> than alphanumeric or national, the value of literal-2 shall be
      *> less than the value of literal-3."  C-BAD is a condition-name
      *> of an item in a record under a CD entry (§2002:A.1.1.2) whose
      *> range 5 THRU 1 does not ascend.
      *> A prohibiting syntax rule: the program shall be refused.
      *> Fails if the descending range is accepted in the
      *> communication section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VR18A.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CREC.
           05 C PIC 9.
              88 C-BAD VALUE 5 THRU 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
       END PROGRAM G2VR18A.
      *>--- test
      *> id: g2-value-sr18-thru-nat
      *> rules: [2002-SR-13.16.61.2-18]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR18b - "when literal-2 is of class
      *> alphanumeric or national, and the runtime collating sequence
      *> is known, the value of literal-2 shall be less than the value
      *> of literal-3."  No locale or alphabet is named, so the
      *> national collating sequence is the native one, known at
      *> compile time; N"B" THRU N"A" does not ascend in it.
      *> A prohibiting syntax rule: the program shall be refused.
      *> Fails if the descending national range is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VR18N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NN PIC N.
           88 N-BAD VALUE N"B" THRU N"A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
       END PROGRAM G2VR18N.
