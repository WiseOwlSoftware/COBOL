      *>--- conformance-case
      *> id: strong02_release_in_a_declarative_of_the_output_procedure
      *> rules: [2002-GR-14.8.36.3-12, 2014-GR-14.9.36.3-13,
      *>    GR-14.9.40.4-13]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.8.36.3 GR12, the same at §2014:14.9.36.3 GR13 and
      *> §2023:14.9.40.4 GR13: the range of the output procedure
      *> includes "all statements in declarative procedures that are
      *> executed as a result of the execution of statements in the
      *> range of the output procedure"; if the range causes the
      *> execution of a RELEASE statement, "the EC-SORT-MERGE-ACTIVE
      *> exception condition is set to exist".
      *> The OPEN of a file that is not there executes the exception
      *> procedure of the file, whose RELEASE is in the range. Fails if
      *> the range does not include the declarative: the line
      *> AFTER-SORT.
       >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02RDO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT NF ASSIGN TO "NOFILE.DAT" FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X.
       FD NF.
       01 NR PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D0 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF.
       D0-P.
           DISPLAY "IN-DECL".
           RELEASE SR.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-SORT-MERGE-ACTIVE.
       D1-P.
           DISPLAY "CAUGHT"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SR
               INPUT PROCEDURE IS IN-P OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "AFTER-SORT".
           STOP RUN.
       IN-P SECTION.
       IN-1.
           MOVE "B" TO SR. RELEASE SR.
       OUT-P SECTION.
       OUT-1.
           RETURN SW AT END DISPLAY "EOF" NOT AT END DISPLAY "O=" SR
           END-RETURN.
           OPEN INPUT NF.
       
