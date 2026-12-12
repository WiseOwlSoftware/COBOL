      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb318-open-extend-access-linage
      *> rules: [SR-14.9.27.3-2]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 14.9.27.3 SR2 - "The EXTEND phrase shall be specified only if the access mode of the
      *> file connector referenced by file-name-1 is sequential and the LINAGE clause is not specified in
      *> the file description entry for file-name-1." One sentence, two conjuncts: FR (ACCESS MODE IS
      *> RANDOM) violates the first and FL (a LINAGE clause) the second. Both compiled clean until
      *> kb/Work PB318; the EXTEND on the LINAGE file ran against an unmodelled page state.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB318EXL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "pb318exr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
           SELECT FL ASSIGN TO "pb318exl.dat".
       DATA DIVISION.
       FILE SECTION.
       FD FR.
       01 FR-REC PIC X(4).
       FD FL LINAGE IS 5 LINES.
       01 FL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN EXTEND FR
           CLOSE FR
           OPEN EXTEND FL
           CLOSE FL
           STOP RUN.
      *>--- test
      *> id: pb6488-s2-open-extend-2002
      *> rules: [SR-14.9.27.3-2]
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of pb318-open-extend-access-linage, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> ISO 1989:2023 14.9.27.3 SR2 - "The EXTEND phrase shall be specified only if the access mode of the
      *> file connector referenced by file-name-1 is sequential and the LINAGE clause is not specified in
      *> the file description entry for file-name-1." One sentence, two conjuncts: FR (ACCESS MODE IS
      *> RANDOM) violates the first and FL (a LINAGE clause) the second. Both compiled clean until
      *> kb/Work PB318; the EXTEND on the LINAGE file ran against an unmodelled page state.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2OPENEXTEND2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "pb318exr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
           SELECT FL ASSIGN TO "pb318exl.dat".
       DATA DIVISION.
       FILE SECTION.
       FD FR.
       01 FR-REC PIC X(4).
       FD FL LINAGE IS 5 LINES.
       01 FL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN EXTEND FR
           CLOSE FR
           OPEN EXTEND FL
           CLOSE FL
           STOP RUN.
      *>--- test
      *> id: pb330-open-multi-file-imp1
      *> rules: [SR-14.9.27.3-3]
      *> portable: unverified
      *>---
      *> ISO 14.9.27.3 SR3 - "An OPEN statement that specifies
      *> file-name-1 more than once shall not be specified in
      *> imperative-statement-1 of an exception-checking PERFORM
      *> statement." file-name-1 is the FORMAT TERM, repeated by the
      *> ellipsis; 14.9.27.4 GR20 calls exactly that form "more than one
      *> file-name is specified in an OPEN statement". F1 and F2 are two
      *> DIFFERENT file-names, and the statement is still banned: the
      *> family (CLOSE 14.9.6.3 SR3, DELETE FILE 14.9.10.3 SR4) bans the
      *> multi-operand statement, because an unsuccessful implicit OPEN
      *> transfers control to the WHEN phrase and abandons the rest.
      *> Until kb/Work PB330 only a REPEATED name was rejected.
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023, so below 2023 the construct gate rejects the whole
      *> format with a different diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB330NEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb330n1.txt".
           SELECT F2 ASSIGN TO "pb330n2.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X(5).
       FD F2.
       01 R-F2 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               OPEN OUTPUT F1 F2
           WHEN EXCEPTION F1
               CONTINUE
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: l1_open_mixed_org_access
      *> rules: [SR-14.9.27.3-4]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.27.3 SR4 — "The files referenced in the OPEN
      *> statement need not all have the same organization or access."
      *> A PERMISSIVE rule: conformance means the compiler imposes no
      *> agreement it was not asked for. ONE OPEN statement names a
      *> SEQUENTIAL/ACCESS SEQUENTIAL file, a RELATIVE/ACCESS RANDOM
      *> file and an INDEXED/ACCESS DYNAMIC file — three organizations
      *> and three access modes in one list — and it is written twice,
      *> once OUTPUT and once INPUT.
      *> Expected values, derived only from the rule text:
      *>  - SR4 makes the mixed list legal, so the program COMPILES.
      *>  - §2023:14.9.27.4 GR20: the result "is the same as if a separate
      *>    OPEN statement had been written for each file-name in the
      *>    same order", so each file-name gets its OWN I-O status.
      *>  - Table 18 (§2023:14.9.27.4 GR4): OUTPUT on an unavailable file =
      *>    "Open causes the file to be created"; INPUT on an available
      *>    file = "Normal open". Successful, no further information ⇒
      *>    §2023:9.1.13.2 GR1, '00', on every leg.
      *>  - The three records read back prove each connector really was
      *>    associated with its OWN file, not with a shared one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OPN03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FQ ASSIGN TO "l1opn03q.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-Q.
           SELECT FR ASSIGN TO "l1opn03r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS ST-R.
           SELECT FX ASSIGN TO "l1opn03x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               FILE STATUS IS ST-X.
       DATA DIVISION.
       FILE SECTION.
       FD FQ.
       01 Q-REC PIC X(6).
       FD FR.
       01 R-REC PIC X(6).
       FD FX.
       01 X-REC.
          05 X-KEY PIC X(3).
          05 X-VAL PIC X(3).
       WORKING-STORAGE SECTION.
       01 RK   PIC 9(4).
       01 ST-Q PIC XX.
       01 ST-R PIC XX.
       01 ST-X PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> ONE OPEN statement over three organizations / three accesses.
           OPEN OUTPUT FQ FR FX
           DISPLAY "OUTQ=" ST-Q
           DISPLAY "OUTR=" ST-R
           DISPLAY "OUTX=" ST-X
           MOVE "QQQQQQ" TO Q-REC
           WRITE Q-REC
           MOVE 2 TO RK
           MOVE "RRRRRR" TO R-REC
           WRITE R-REC
           MOVE "X01" TO X-KEY
           MOVE "XXX" TO X-VAL
           WRITE X-REC
           CLOSE FQ FR FX
           DISPLAY "CLSQ=" ST-Q
           DISPLAY "CLSR=" ST-R
           DISPLAY "CLSX=" ST-X
      *> The same mixed list again, this time INPUT.
           OPEN INPUT FQ FR FX
           DISPLAY "INQ=" ST-Q
           DISPLAY "INR=" ST-R
           DISPLAY "INX=" ST-X
           READ FQ AT END CONTINUE END-READ
           DISPLAY "QREC=" Q-REC
           MOVE 2 TO RK
           READ FR INVALID KEY CONTINUE END-READ
           DISPLAY "RREC=" R-REC
           READ FX NEXT AT END CONTINUE END-READ
           DISPLAY "XREC=" X-KEY X-VAL
           CLOSE FQ FR FX
           GOBACK.
       END PROGRAM L1OPN03.
      *>--- test
      *> id: pb317-open-norewind-relative
      *> rules: [SR-14.9.27.3-5]
      *> portable: unverified
      *>---
      *> ISO 14.9.27.3 SR5: "The NO REWIND phrase may be specified only
      *> for sequential files." The file below is RELATIVE, so the
      *> phrase is not admissible. The rule is edition-invariant, hence
      *> all four editions. It is the OPEN twin of 14.9.6.3 SR1, which
      *> negative/pb140-close-norewind-indexed already pins for CLOSE;
      *> only the CLOSE spelling had a screen before kb/Work PB317.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB317N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "pb317n1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-RK.
       DATA DIVISION.
       FILE SECTION.
       FD R.
       01 R-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT R WITH NO REWIND
           STOP RUN.
      *>--- test
      *> id: pb317-open-norewind-extend
      *> rules: [SR-14.9.27.3-6]
      *> portable: unverified
      *>---
      *> ISO 14.9.27.3 SR6: "The NO REWIND phrase may be specified only
      *> when the INPUT or OUTPUT phrase is specified." The group below
      *> is EXTEND, so the phrase is not admissible even though the file
      *> is sequential and SR5 is satisfied - the two syntax rules are
      *> independent and each needs its own witness. 14.9.27.4 GR12 a)
      *> corroborates SR6 by naming only EXTEND as the mode that
      *> suppresses the beginning-of-file positioning the phrase talks
      *> about. Edition-invariant, hence all four editions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB317N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb317n2.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           OPEN EXTEND S WITH NO REWIND
           STOP RUN.
