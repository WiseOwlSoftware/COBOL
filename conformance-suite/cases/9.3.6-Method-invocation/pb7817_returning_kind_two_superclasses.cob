      *>--- conformance-case
      *> id: pb7817_returning_kind_two_superclasses
      *> rules: [2014-GR-9.3.6-L2.2, GR-9.3.6-L2.2,
      *>    2014-GR-9.3.6-L2.4, GR-9.3.6-L2.4, 2014-GR-9.3.6-p9,
      *>    2002-SR-11.2.2-7]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB7817 - two inherited methods of one name differ
      *> only in the returning item: PIC X(4) in R7817E, a group of
      *> 4 characters in R7817G. The method resolution signature
      *> has the clauses of the returning item (§2014:9.3.5.2 6),
      *> §2023:9.3.5.3 6)), so the two are different, and they
      *> conform to each other. R7817EG inherits R7817E first,
      *> R7817GE the reverse.
      *> "A method invocation is considered to match exactly if all
      *> parameters match exactly" (§2014:9.3.6, §2023:9.3.6): with
      *> no parameter each is an exact match, so step 2 binds the
      *> first in the order of the INHERITS clause whatever the
      *> returning item of the statement is: ELEM for R7817EG and
      *> GRUP for R7817GE, through a typed reference and a
      *> universal one.
      *> R7817PE and R7817PG have a PIC 9(4) formal too. N3, PIC
      *> 9(3) by content, matches it and not exactly, and step 4
      *> takes the same order: ELEM, GRUP. COBOL-2002 binds by
      *> name, in the same order (§2002:9.3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7817MN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R7817EG
           CLASS R7817GE
           CLASS R7817PEG
           CLASS R7817PGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EL PIC X(4).
       01  GR.
           05  GR1 PIC X(4).
       01  N3 PIC 9(3) VALUE 7.
       01  EG USAGE OBJECT REFERENCE R7817EG.
       01  GE USAGE OBJECT REFERENCE R7817GE.
       01  PEG USAGE OBJECT REFERENCE R7817PEG.
       01  PGE USAGE OBJECT REFERENCE R7817PGE.
       01  U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE R7817EG "NEW" RETURNING EG
           INVOKE R7817GE "NEW" RETURNING GE
           INVOKE R7817PEG "NEW" RETURNING PEG
           INVOKE R7817PGE "NEW" RETURNING PGE
           INVOKE EG "RX" RETURNING EL
           DISPLAY EL
           INVOKE EG "RX" RETURNING GR
           DISPLAY GR
           SET U TO EG
           INVOKE U "RX" RETURNING EL
           DISPLAY EL
           INVOKE GE "RX" RETURNING EL
           DISPLAY EL
           INVOKE GE "RX" RETURNING GR
           DISPLAY GR
           SET U TO GE
           INVOKE U "RX" RETURNING EL
           DISPLAY EL
           INVOKE PEG "RX" USING BY CONTENT N3
               RETURNING EL
           DISPLAY EL
           INVOKE PGE "RX" USING BY CONTENT N3
               RETURNING EL
           DISPLAY EL
           STOP RUN.
       END PROGRAM R7817MN.
       IDENTIFICATION DIVISION.
       CLASS-ID. R7817E INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "ELEM" TO R.
       END METHOD RX.
       END OBJECT.
       END CLASS R7817E.
       IDENTIFICATION DIVISION.
       CLASS-ID. R7817G INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R.
           05  R1 PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "GRUP" TO R.
       END METHOD RX.
       END OBJECT.
       END CLASS R7817G.
       IDENTIFICATION DIVISION.
       CLASS-ID. R7817EG INHERITS R7817E R7817G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R7817E
           CLASS R7817G.
       END CLASS R7817EG.
       IDENTIFICATION DIVISION.
       CLASS-ID. R7817GE INHERITS R7817G R7817E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R7817G
           CLASS R7817E.
       END CLASS R7817GE.
       IDENTIFICATION DIVISION.
       CLASS-ID. R7817PE INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC 9(4).
       01  R PIC X(4).
       PROCEDURE DIVISION USING P RETURNING R.
           MOVE "ELEM" TO R.
       END METHOD RX.
       END OBJECT.
       END CLASS R7817PE.
       IDENTIFICATION DIVISION.
       CLASS-ID. R7817PG INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC 9(4).
       01  R.
           05  R1 PIC X(4).
       PROCEDURE DIVISION USING P RETURNING R.
           MOVE "GRUP" TO R.
       END METHOD RX.
       END OBJECT.
       END CLASS R7817PG.
       IDENTIFICATION DIVISION.
       CLASS-ID. R7817PEG INHERITS R7817PE R7817PG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R7817PE
           CLASS R7817PG.
       END CLASS R7817PEG.
       IDENTIFICATION DIVISION.
       CLASS-ID. R7817PGE INHERITS R7817PG R7817PE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R7817PG
           CLASS R7817PE.
       END CLASS R7817PGE.
