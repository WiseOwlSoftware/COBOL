      *>--- conformance-case
      *> id: pb7033_global_data_rules_85
      *> rules: [1985-SR-X.4.6.3-2, 1985-SR-X.4.6.3-3, 1985-GR-X.4.6.4-3,
      *>     1985-GR-X.4.3.1-p1, 1985-FMT-X.4.3.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.4.6.3 SR2: "In the same Data Division, the data
      *> description entries for any two data items for which the same
      *> data-name is specified must not include the GLOBAL clause":
      *> GNAME is specified in GREC (which includes GLOBAL) and in LREC
      *> (which does not), so at most one of the two includes it; each
      *> is
      *> named by qualification. SR3: the files SF1 and SF2 are named in
      *> a SAME RECORD AREA clause and neither their file description
      *> entries nor their records include GLOBAL. §1985:X.4.6.4 GR3:
      *> "If the GLOBAL clause is used in a data description entry which
      *> contains the REDEFINES clause, it is only the subject of that
      *> REDEFINES clause which possesses the global attribute": ALT,
      *> the
      *> subject, is global and is read in the contained program, which
      *> declares a BASE of its own, so that BASE is the object of the
      *> REDEFINES in the container and is not seen in the contained
      *> program.
      *> §1985:X.4.3.1 p1: the level 01 entry of the Working-Storage
      *> Section "determines whether the data record and its subordinate
      *> data items have local names or global names": GDEEP,
      *> subordinate
      *> to the global GREC, is read in the contained program by its
      *> plain name, and the GNAME of the local LREC is not.
      *> The legs fail if the contained program reads the container's
      *> BASE or LREC instead of its own item, cannot read ALT, or the
      *> shared record area of SF1 and SF2 does not carry the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-GA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF1 ASSIGN TO "PB7033G1".
           SELECT SF2 ASSIGN TO "PB7033G2".
       I-O-CONTROL.
           SAME RECORD AREA FOR SF1 SF2.
       DATA DIVISION.
       FILE SECTION.
       FD  SF1.
       01  SF1-REC PIC X(5).
       FD  SF2.
       01  SF2-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  BASE PIC X(4) VALUE "BASE".
       01  ALT REDEFINES BASE GLOBAL PIC X(4).
       01  GREC GLOBAL.
           05  GNAME PIC X(3) VALUE "GGG".
           05  GSUB.
               10  GDEEP PIC X(2) VALUE "DD".
       01  LREC.
           05  GNAME PIC X(3) VALUE "LLL".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF1.
           MOVE "ONE.." TO SF1-REC.
           WRITE SF1-REC.
           CLOSE SF1.
           OPEN INPUT SF1.
           READ SF1 AT END DISPLAY "GA FILE EMPTY".
           DISPLAY "GA AREA " SF2-REC.
           CLOSE SF1.
           CALL "PB7033-GB".
           DISPLAY "GA " GNAME OF GREC " " GNAME OF LREC.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-GB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BASE PIC X(4) VALUE "OWN!".
       PROCEDURE DIVISION.
       GB-PARA.
           DISPLAY "GB ALT " ALT.
           DISPLAY "GB BASE " BASE.
           DISPLAY "GB GNAME " GNAME OF GREC.
           DISPLAY "GB GDEEP " GDEEP.
           MOVE "CHG" TO GNAME OF GREC.
           EXIT PROGRAM.
       END PROGRAM PB7033-GB.
       END PROGRAM PB7033-GA.
