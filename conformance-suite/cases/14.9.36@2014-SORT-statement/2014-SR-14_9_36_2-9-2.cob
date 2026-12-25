      *>--- conformance-case
      *> id: 2014-SR-14_9_36_2-9-2
      *> rules: [2014-SR-14.9.36.2-9, 2002-SR-14.8.36.2-9,
      *>    SR-14.9.40.3-9, 1985-SR-XI.4.4.3-8]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-14_9_36_2-9-2-control
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.2 SR9 (§2002:14.8.36.2 SR9, §2023:14.9.40.3 SR9,
      *> §1985:XI.4.4.3 SR8): for an indexed file-name-3 the item of
      *> "the first specification of data-name-1" shall lie where the
      *> prime record key lies. IK is the characters 1 and 2 of the
      *> record of F, as SK is of SR, but the first key is SV and SK is
      *> the second.
      *> Fails if a compiler is content with any key that lies there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR9B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SR9BW.TMP".
           SELECT U ASSIGN TO "SR9BU.DAT".
           SELECT F ASSIGN TO "SR9BF.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC XX.
          05 SV PIC XX.
       FD U.
       01 UR PIC X(4).
       FD F.
       01 FR.
          05 IK PIC XX.
          05 IV PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT U
           MOVE "0201" TO UR
           WRITE UR
           MOVE "0102" TO UR
           WRITE UR
           CLOSE U
<<         SORT SW ASCENDING KEY SV SK
               USING U GIVING F
           OPEN INPUT F
           PERFORM 2 TIMES
               READ F
                   AT END DISPLAY "NO RECORD"
                   NOT AT END DISPLAY FR
               END-READ
           END-PERFORM
           CLOSE F
           STOP RUN.
