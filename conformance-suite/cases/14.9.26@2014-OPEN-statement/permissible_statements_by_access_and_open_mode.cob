      *>--- conformance-case
      *> id: permissible_statements_by_access_and_open_mode
      *> rules: [2014-GR-14.9.26.3-6, 2014-GR-14.9.26.3-4,
      *>    GR-14.9.27.4-8]
      *> accept: {from: 2014}
      *> requires: [A.3-31, A.3-32, A.3-34, A.3-35, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.26.3 GR6: "For a given file connector, an OPEN
      *> statement shall be successfully executed prior to the
      *> execution of any other permissible input-output statement. In
      *> table 21, Permissible I-O statements by access mode and open
      *> mode, 'X' at an intersection indicates that the specified
      *> statement, used in the access mode given for that row, may be
      *> used with the open mode given at the top of the column."
      *> Every cell of table 21 is executed for the sequential,
      *> relative and indexed organizations, after a successful OPEN in
      *> its mode; the first line shows the statements before any OPEN.
      *> A line names the file, the mode and the status of each
      *> statement. An X is the status 00. A blank is a statement that
      *> is not permitted, with the status of §2014:9.1.12.6:
      *>   READ and START ............ item 7, 47
      *>   WRITE ..................... item 8, 48
      *>   DELETE and REWRITE ........ item 9, 49
      *> In sequential access the status 43 (item 3: the last statement
      *> before a DELETE or REWRITE was not a successful READ) can
      *> apply beside 49, and "If more than one value applies, the
      *> implementor determines which" (§2014:9.1.12). In input mode
      *> each REWRITE and DELETE follows a successful READ, so 49 alone
      *> applies. In output and extend mode of sequential access no
      *> READ can succeed, so only the first digit is shown, as 4x.
      *> A status 4x is critical: the USE procedure takes it and
      *> resumes at the next statement (§2014:14.9.31.3 GR2).
      *> Table 20 of 2023 (§2023:14.9.27.4 GR8) has the same cells, and
      *> §2023:9.1.13.7 the same status values.
      *> Two blanks are refused in source text and are not written:
      *> START in random access, and DELETE for a sequential file. A
      *> file is opened in extend mode in sequential access only.
      *> Fails if a statement is permitted in another mode, refused in
      *> one with an X, or refused with the status of another rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TABLE21.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT QS ASSIGN TO "table21qs.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
           SELECT LS ASSIGN TO "table21ls.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS LS-KEY
               FILE STATUS IS ST.
           SELECT LR ASSIGN TO "table21lr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS LR-KEY
               FILE STATUS IS ST.
           SELECT LD ASSIGN TO "table21ld.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS LD-KEY
               FILE STATUS IS ST.
           SELECT XS ASSIGN TO "table21xs.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XS-KEY
               FILE STATUS IS ST.
           SELECT XR ASSIGN TO "table21xr.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XR-KEY
               FILE STATUS IS ST.
           SELECT XD ASSIGN TO "table21xd.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XD-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  QS.
       01  QS-REC.
           05  FILLER PIC X(4).
           05  FILLER PIC X(3).
       FD  LS.
       01  LS-REC.
           05  FILLER PIC X(4).
           05  FILLER PIC X(3).
       FD  LR.
       01  LR-REC.
           05  FILLER PIC X(4).
           05  FILLER PIC X(3).
       FD  LD.
       01  LD-REC.
           05  FILLER PIC X(4).
           05  FILLER PIC X(3).
       FD  XS.
       01  XS-REC.
           05  XS-KEY PIC X(4).
           05  FILLER PIC X(3).
       FD  XR.
       01  XR-REC.
           05  XR-KEY PIC X(4).
           05  FILLER PIC X(3).
       FD  XD.
       01  XD-REC.
           05  XD-KEY PIC X(4).
           05  FILLER PIC X(3).
       WORKING-STORAGE SECTION.
       01  LS-KEY PIC 9(4) VALUE 1.
       01  LR-KEY PIC 9(4) VALUE 1.
       01  LD-KEY PIC 9(4) VALUE 1.
       01  ST     PIC XX.
       01  OP     PIC X(8).
       01  T      PIC X(9).
       01  P      PIC 99 VALUE 1.
       01  L      PIC X(72) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       REFUSED SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE
               ON QS LS LR LD XS XR XD.
       REFUSED-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           PERFORM BEFORE-OPEN
           PERFORM QS-OUTPUT
           PERFORM QS-INPUT
           PERFORM QS-I-O
           PERFORM QS-EXTEND
           PERFORM LS-OUTPUT
           PERFORM LS-INPUT
           PERFORM LS-I-O
           PERFORM LS-EXTEND
           PERFORM LR-OUTPUT
           PERFORM LR-INPUT
           PERFORM LR-I-O
           PERFORM LD-OUTPUT
           PERFORM LD-INPUT
           PERFORM LD-I-O
           PERFORM XS-OUTPUT
           PERFORM XS-INPUT
           PERFORM XS-I-O
           PERFORM XS-EXTEND
           PERFORM XR-OUTPUT
           PERFORM XR-INPUT
           PERFORM XR-I-O
           PERFORM XD-OUTPUT
           PERFORM XD-INPUT
           PERFORM XD-I-O
           STOP RUN.
       BEFORE-OPEN.
           READ XD
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           START XD KEY IS EQUAL TO XD-KEY
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           WRITE XD-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           REWRITE XD-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           DELETE XD RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           MOVE "CLOSED" TO T
           PERFORM SHOW-LINE.
       QS-OUTPUT.
           OPEN OUTPUT QS
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE "K001V01" TO QS-REC
           WRITE QS-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           MOVE "K002V02" TO QS-REC
           WRITE QS-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           READ QS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           START QS FIRST
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           REWRITE QS-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-DIGIT
           CLOSE QS
           MOVE "QS OUTPUT" TO T
           PERFORM SHOW-LINE.
       QS-INPUT.
           OPEN INPUT QS
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           READ QS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE QS-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           START QS FIRST
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           MOVE "K003V03" TO QS-REC
           WRITE QS-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           CLOSE QS
           MOVE "QS INPUT" TO T
           PERFORM SHOW-LINE.
       QS-I-O.
           OPEN I-O QS
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           READ QS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE QS-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           START QS FIRST
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           MOVE "K003V03" TO QS-REC
           WRITE QS-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           CLOSE QS
           MOVE "QS I-O" TO T
           PERFORM SHOW-LINE.
       QS-EXTEND.
           OPEN EXTEND QS
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE "K004V04" TO QS-REC
           WRITE QS-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           READ QS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           START QS FIRST
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           REWRITE QS-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-DIGIT
           CLOSE QS
           MOVE "QS EXTEND" TO T
           PERFORM SHOW-LINE.
       LS-OUTPUT.
           OPEN OUTPUT LS
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE "K001V01" TO LS-REC
           WRITE LS-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           MOVE "K002V02" TO LS-REC
           WRITE LS-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           READ LS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           MOVE 1 TO LS-KEY
           START LS KEY IS EQUAL TO LS-KEY
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           REWRITE LS-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-DIGIT
           DELETE LS RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-DIGIT
           CLOSE LS
           MOVE "LS OUTPUT" TO T
           PERFORM SHOW-LINE.
       LS-INPUT.
           OPEN INPUT LS
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           READ LS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE LS-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           READ LS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           DELETE LS RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           MOVE 1 TO LS-KEY
           START LS KEY IS EQUAL TO LS-KEY
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           MOVE "K003V03" TO LS-REC
           WRITE LS-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           CLOSE LS
           MOVE "LS INPUT" TO T
           PERFORM SHOW-LINE.
       LS-I-O.
           OPEN I-O LS
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           READ LS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE LS-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           READ LS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           DELETE LS RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           MOVE 1 TO LS-KEY
           START LS KEY IS EQUAL TO LS-KEY
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           MOVE "K003V03" TO LS-REC
           WRITE LS-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           CLOSE LS
           MOVE "LS I-O" TO T
           PERFORM SHOW-LINE.
       LS-EXTEND.
           OPEN EXTEND LS
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE "K004V04" TO LS-REC
           WRITE LS-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           READ LS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           MOVE 1 TO LS-KEY
           START LS KEY IS EQUAL TO LS-KEY
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           REWRITE LS-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-DIGIT
           DELETE LS RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-DIGIT
           CLOSE LS
           MOVE "LS EXTEND" TO T
           PERFORM SHOW-LINE.
       LR-OUTPUT.
           OPEN OUTPUT LR
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE "K001V01" TO LR-REC
           MOVE 1 TO LR-KEY
           WRITE LR-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           MOVE "K002V02" TO LR-REC
           MOVE 2 TO LR-KEY
           WRITE LR-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           MOVE 1 TO LR-KEY
           READ LR
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE LR-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           DELETE LR RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           CLOSE LR
           MOVE "LR OUTPUT" TO T
           PERFORM SHOW-LINE.
       LR-INPUT.
           OPEN INPUT LR
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE 1 TO LR-KEY
           READ LR
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE LR-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           MOVE 2 TO LR-KEY
           READ LR
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           DELETE LR RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           MOVE "K003V03" TO LR-REC
           MOVE 3 TO LR-KEY
           WRITE LR-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           CLOSE LR
           MOVE "LR INPUT" TO T
           PERFORM SHOW-LINE.
       LR-I-O.
           OPEN I-O LR
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE 1 TO LR-KEY
           READ LR
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE LR-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           MOVE 2 TO LR-KEY
           READ LR
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           DELETE LR RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           MOVE "K003V03" TO LR-REC
           MOVE 3 TO LR-KEY
           WRITE LR-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           CLOSE LR
           MOVE "LR I-O" TO T
           PERFORM SHOW-LINE.
       LD-OUTPUT.
           OPEN OUTPUT LD
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE "K001V01" TO LD-REC
           MOVE 1 TO LD-KEY
           WRITE LD-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           MOVE "K002V02" TO LD-REC
           MOVE 2 TO LD-KEY
           WRITE LD-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           MOVE 1 TO LD-KEY
           READ LD
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           MOVE 1 TO LD-KEY
           START LD KEY IS EQUAL TO LD-KEY
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           REWRITE LD-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           DELETE LD RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           CLOSE LD
           MOVE "LD OUTPUT" TO T
           PERFORM SHOW-LINE.
       LD-INPUT.
           OPEN INPUT LD
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE 1 TO LD-KEY
           READ LD
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE LD-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           MOVE 2 TO LD-KEY
           READ LD
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           DELETE LD RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           MOVE 1 TO LD-KEY
           START LD KEY IS EQUAL TO LD-KEY
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           MOVE "K003V03" TO LD-REC
           MOVE 3 TO LD-KEY
           WRITE LD-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           CLOSE LD
           MOVE "LD INPUT" TO T
           PERFORM SHOW-LINE.
       LD-I-O.
           OPEN I-O LD
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE 1 TO LD-KEY
           READ LD
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE LD-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           MOVE 2 TO LD-KEY
           READ LD
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           DELETE LD RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           MOVE 1 TO LD-KEY
           START LD KEY IS EQUAL TO LD-KEY
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           MOVE "K003V03" TO LD-REC
           MOVE 3 TO LD-KEY
           WRITE LD-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           CLOSE LD
           MOVE "LD I-O" TO T
           PERFORM SHOW-LINE.
       XS-OUTPUT.
           OPEN OUTPUT XS
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE "K001V01" TO XS-REC
           WRITE XS-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           MOVE "K002V02" TO XS-REC
           WRITE XS-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           READ XS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           MOVE "K001" TO XS-KEY
           START XS KEY IS EQUAL TO XS-KEY
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           REWRITE XS-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-DIGIT
           DELETE XS RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-DIGIT
           CLOSE XS
           MOVE "XS OUTPUT" TO T
           PERFORM SHOW-LINE.
       XS-INPUT.
           OPEN INPUT XS
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           READ XS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE XS-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           READ XS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           DELETE XS RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           MOVE "K001" TO XS-KEY
           START XS KEY IS EQUAL TO XS-KEY
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           MOVE "K003V03" TO XS-REC
           WRITE XS-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           CLOSE XS
           MOVE "XS INPUT" TO T
           PERFORM SHOW-LINE.
       XS-I-O.
           OPEN I-O XS
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           READ XS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE XS-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           READ XS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           DELETE XS RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           MOVE "K001" TO XS-KEY
           START XS KEY IS EQUAL TO XS-KEY
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           MOVE "K003V03" TO XS-REC
           WRITE XS-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           CLOSE XS
           MOVE "XS I-O" TO T
           PERFORM SHOW-LINE.
       XS-EXTEND.
           OPEN EXTEND XS
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE "K004V04" TO XS-REC
           WRITE XS-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           READ XS AT END CONTINUE END-READ
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           MOVE "K001" TO XS-KEY
           START XS KEY IS EQUAL TO XS-KEY
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           REWRITE XS-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-DIGIT
           DELETE XS RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-DIGIT
           CLOSE XS
           MOVE "XS EXTEND" TO T
           PERFORM SHOW-LINE.
       XR-OUTPUT.
           OPEN OUTPUT XR
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE "K001V01" TO XR-REC
           WRITE XR-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           MOVE "K002V02" TO XR-REC
           WRITE XR-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           MOVE "K001" TO XR-KEY
           READ XR
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE XR-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           DELETE XR RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           CLOSE XR
           MOVE "XR OUTPUT" TO T
           PERFORM SHOW-LINE.
       XR-INPUT.
           OPEN INPUT XR
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE "K001" TO XR-KEY
           READ XR
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE XR-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           MOVE "K002" TO XR-KEY
           READ XR
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           DELETE XR RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           MOVE "K003V03" TO XR-REC
           WRITE XR-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           CLOSE XR
           MOVE "XR INPUT" TO T
           PERFORM SHOW-LINE.
       XR-I-O.
           OPEN I-O XR
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE "K001" TO XR-KEY
           READ XR
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE XR-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           MOVE "K002" TO XR-KEY
           READ XR
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           DELETE XR RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           MOVE "K003V03" TO XR-REC
           WRITE XR-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           CLOSE XR
           MOVE "XR I-O" TO T
           PERFORM SHOW-LINE.
       XD-OUTPUT.
           OPEN OUTPUT XD
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE "K001V01" TO XD-REC
           WRITE XD-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           MOVE "K002V02" TO XD-REC
           WRITE XD-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           MOVE "K001" TO XD-KEY
           READ XD
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           MOVE "K001" TO XD-KEY
           START XD KEY IS EQUAL TO XD-KEY
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           REWRITE XD-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           DELETE XD RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           CLOSE XD
           MOVE "XD OUTPUT" TO T
           PERFORM SHOW-LINE.
       XD-INPUT.
           OPEN INPUT XD
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE "K001" TO XD-KEY
           READ XD
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE XD-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           MOVE "K002" TO XD-KEY
           READ XD
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           DELETE XD RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           MOVE "K001" TO XD-KEY
           START XD KEY IS EQUAL TO XD-KEY
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           MOVE "K003V03" TO XD-REC
           WRITE XD-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           CLOSE XD
           MOVE "XD INPUT" TO T
           PERFORM SHOW-LINE.
       XD-I-O.
           OPEN I-O XD
           MOVE "OPEN" TO OP
           PERFORM ADD-STATUS
           MOVE "K001" TO XD-KEY
           READ XD
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           REWRITE XD-REC
           MOVE "REWRITE" TO OP
           PERFORM ADD-STATUS
           MOVE "K002" TO XD-KEY
           READ XD
           MOVE "READ" TO OP
           PERFORM ADD-STATUS
           DELETE XD RECORD
           MOVE "DELETE" TO OP
           PERFORM ADD-STATUS
           MOVE "K001" TO XD-KEY
           START XD KEY IS EQUAL TO XD-KEY
           MOVE "START" TO OP
           PERFORM ADD-STATUS
           MOVE "K003V03" TO XD-REC
           WRITE XD-REC
           MOVE "WRITE" TO OP
           PERFORM ADD-STATUS
           CLOSE XD
           MOVE "XD I-O" TO T
           PERFORM SHOW-LINE.
       ADD-STATUS.
           STRING OP DELIMITED BY SPACE " " ST " " DELIMITED BY SIZE
               INTO L WITH POINTER P.
       ADD-DIGIT.
           STRING OP DELIMITED BY SPACE " " ST (1:1) "x "
               DELIMITED BY SIZE INTO L WITH POINTER P.
       SHOW-LINE.
           DISPLAY T " " L
           MOVE SPACES TO L
           MOVE 1 TO P.
