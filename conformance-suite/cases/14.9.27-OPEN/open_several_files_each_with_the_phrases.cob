      *>--- conformance-case
      *> id: open_several_files_each_with_the_phrases
      *> rules: [2002-GR-14.8.26.3-19, 2014-GR-14.9.26.3-19,
      *>    GR-14.9.27.4-20, 2014-FMT-14.9.26.1]
      *> accept: {from: 2002}
      *> requires: [A.3-33, A.4.7, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.27.4 GR20 (§2014:14.9.26.3 GR19, §2002:14.8.26.3
      *> GR19): the result is "the same as if a separate OPEN statement
      *> had been written for each file-name in the same order as
      *> specified in the OPEN statement. These separate OPEN statements
      *> would each have the same open mode specification, the
      *> sharing-phrase, retry-phrase, and REWIND phrase as specified in
      *> the OPEN statement."
      *> REWIND: NO REWIND is written for the first file, then for the
      *> second. On a medium with no reel the phrase is ignored and
      *> gives 07 (GR11), so the 07 stands with the file that has it.
      *> SHARING: HP and HQ are opened in one statement SHARING WITH NO
      *> OTHER, and P and Q, the other connectors, are both refused with
      *> 61.
      *> RETRY: the expression of the phrase is FREEONE, which closes HP
      *> when it is activated first and HQ the second time. Each OPEN
      *> has the phrase, so P gets its file, and then Q. Fails if the
      *> phrase holds for the first file only, or if its expression is
      *> evaluated once: Q stays refused.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FREEONE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT HP ASSIGN TO "opnsevp.dat"
               LOCK MODE IS MANUAL.
           SELECT HQ ASSIGN TO "opnsevq.dat"
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD HP IS EXTERNAL.
       01 HP-R PIC X(3).
       FD HQ IS EXTERNAL.
       01 HQ-R PIC X(3).
       WORKING-STORAGE SECTION.
       01 NTH PIC 9 EXTERNAL.
       LINKAGE SECTION.
       01 TRIES PIC 9.
       PROCEDURE DIVISION RETURNING TRIES.
       MAIN-P.
           ADD 1 TO NTH
           IF NTH = 1 CLOSE HP DISPLAY "HP CLOSED" END-IF
           IF NTH = 2 CLOSE HQ DISPLAY "HQ CLOSED" END-IF
           MOVE 3 TO TRIES
           GOBACK.
       END FUNCTION FREEONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNSEV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FREEONE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT HP ASSIGN TO "opnsevp.dat"
               LOCK MODE IS MANUAL.
           SELECT HQ ASSIGN TO "opnsevq.dat"
               LOCK MODE IS MANUAL.
           SELECT P ASSIGN TO "opnsevp.dat"
               LOCK MODE IS MANUAL FILE STATUS IS SP.
           SELECT Q ASSIGN TO "opnsevq.dat"
               LOCK MODE IS MANUAL FILE STATUS IS SQ.
       DATA DIVISION.
       FILE SECTION.
       FD HP IS EXTERNAL.
       01 HP-R PIC X(3).
       FD HQ IS EXTERNAL.
       01 HQ-R PIC X(3).
       FD P.
       01 P-R PIC X(3).
       FD Q.
       01 Q-R PIC X(3).
       WORKING-STORAGE SECTION.
       01 NTH PIC 9 EXTERNAL.
       01 SP PIC XX.
       01 SQ PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON P Q.
       E-1-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 0 TO NTH
           OPEN OUTPUT P WITH NO REWIND Q
           DISPLAY "REWIND " SP " " SQ
           CLOSE P Q
           OPEN OUTPUT P Q WITH NO REWIND
           DISPLAY "REWIND " SP " " SQ
           MOVE "PPP" TO P-R
           WRITE P-R
           MOVE "QQQ" TO Q-R
           WRITE Q-R
           CLOSE P Q
           OPEN INPUT SHARING WITH NO OTHER HP HQ
           MOVE "??" TO SP SQ
           OPEN INPUT SHARING WITH ALL OTHER P Q
           DISPLAY "SHARING " SP " " SQ
           OPEN INPUT SHARING WITH ALL OTHER
               RETRY FREEONE TIMES P Q
           DISPLAY "RETRY " SP " " SQ
           READ P AT END DISPLAY "AT END" END-READ
           READ Q AT END DISPLAY "AT END" END-READ
           DISPLAY P-R " " Q-R
           CLOSE P Q
           STOP RUN.
       END PROGRAM OPNSEV.
