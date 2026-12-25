      *>--- conformance-case
      *> id: merge_files_in_the_open_mode
      *> rules: [2014-GR-14.9.23.3-7, GR-14.9.24.4-7,
      *>    2014-GR-14.9.23.3-12, GR-14.9.24.4-12,
      *>    2002-GR-14.8.23.3-7, 2002-GR-14.8.23.3-12,
      *>    GR-14.6.13.1.6-T13.144, 2014-GR-14.6.12.1.5-T14.119,
      *>    2002-GR-14.5.12.1.5-T14.108]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.4 GR7: a USING file shall not be in the open mode
      *> at the start of the MERGE, "otherwise the
      *> EC-SORT-MERGE-FILE-OPEN exception condition is set to exist and
      *> the execution of the MERGE statement terminates." GR12 has the
      *> same rule for a GIVING file.
      *> 1: IN1 is open. The USE procedure displays the name of the
      *> condition and resumes at the next statement. The statement has
      *> written nothing: OUT1 still has its record OLD.
      *> 2: IN2, the second USING file, is open and IN1 is not. The
      *> condition is the same, and OUT1 still has its record.
      *> 3: OUT2 is open. The condition is the same and OUT1, the other
      *> GIVING file, still has its record.
      *> 4: no file is open, and the merged records are in OUT1.
       >>TURN EC-SORT-MERGE-FILE-OPEN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGMODE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "mrgmode1.dat".
           SELECT IN2 ASSIGN TO "mrgmode2.dat".
           SELECT OUT1 ASSIGN TO "mrgmode3.dat".
           SELECT OUT2 ASSIGN TO "mrgmode4.dat".
           SELECT SW ASSIGN TO "mrgmode.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-R PIC X(3).
       FD  IN2.
       01  IN2-R PIC X(3).
       FD  OUT1.
       01  OUT1-R PIC X(3).
       FD  OUT2.
       01  OUT2-R PIC X(3).
       SD  SW.
       01  SW-R PIC X(3).
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-FILE-OPEN.
       D-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT IN1 IN2 OUT1
           MOVE "AAA" TO IN1-R
           WRITE IN1-R
           MOVE "BBB" TO IN2-R
           WRITE IN2-R
           MOVE "OLD" TO OUT1-R
           WRITE OUT1-R
           CLOSE IN1 IN2 OUT1
           DISPLAY "1"
           OPEN INPUT IN1
           MERGE SW ON ASCENDING KEY SW-R
               USING IN1 IN2 GIVING OUT1
           CLOSE IN1
           PERFORM SHOW-OUT1
           DISPLAY "2"
           OPEN INPUT IN2
           MERGE SW ON ASCENDING KEY SW-R
               USING IN1 IN2 GIVING OUT1
           CLOSE IN2
           PERFORM SHOW-OUT1
           DISPLAY "3"
           OPEN OUTPUT OUT2
           MERGE SW ON ASCENDING KEY SW-R
               USING IN1 IN2 GIVING OUT1 OUT2
           CLOSE OUT2
           PERFORM SHOW-OUT1
           DISPLAY "4"
           MERGE SW ON ASCENDING KEY SW-R
               USING IN1 IN2 GIVING OUT1
           PERFORM SHOW-OUT1
           STOP RUN.
       SHOW-OUT1.
           MOVE "N" TO EOF-SW
           OPEN INPUT OUT1
           PERFORM UNTIL EOF-SW = "Y"
               READ OUT1
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY OUT1-R
               END-READ
           END-PERFORM
           CLOSE OUT1.
