      *>--- conformance-case
      *> id: w85_pb7024_scope_terminators
      *> rules: [1985-GR-IV.4.4.4-p1, 1985-GR-IV.4.4.4-T1.1,
      *>    1985-GR-IV.4.4.4-T1.2, 1985-GR-IV.4.4.4-T1.3,
      *>    1985-GR-IV.4.4.4-T1.4, 1985-GR-IV.4.4.4-T1.5,
      *>    1985-GR-IV.4.4.4-T1.6, 1985-GR-IV.4.4.4-T1.7,
      *>    2014-SR-14.5.2.1-p1, 1985-GR-IX.4.6.4-11,
      *>    1985-GR-XI.4.3.4-4, 1985-GR-VI.6.6.4-5,
      *>    1985-GR-VI.6.27.4-20]
      *> accept: [85, 2014]
      *> requires: [A.3-31, A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024. §1985:IV.4.4.4: "Scope terminators serve to
      *> delimit the scope of certain Procedure Division statements",
      *> and Table 1 lists the explicit ones. Each conditional statement
      *> sits inside IF ... END-IF with a DISPLAY after its terminator;
      *> the DISPLAY runs only if the terminator ended the conditional
      *> phrase, and no phrase triggers. The SEARCH finds no element
      *> equal to "Q" and has no AT END phrase, so the search ends and
      *> "control passes to the end of the SEARCH statement"
      *> (§1985:VI.6.22.4 GR2a, by GR2b); were END-SEARCH not its end,
      *> the DISPLAY after it would belong to the WHEN phrase and not
      *> run. Every terminator of the table but END-RECEIVE is used
      *> here; a RECEIVE executes only against queues defined to the
      *> message control system, so END-RECEIVE is witnessed at
      *> compile time by w85_pb7024_receive_forms_accepted, where it
      *> must end a RECEIVE inside an ON SIZE ERROR phrase for the NOT
      *> ON SIZE ERROR phrase after it to belong to the ADD.
      *> Numbers are shown through edited items, and the SORT key is
      *> numeric (22 and 11 are released, 11 comes back first), so no
      *> line depends on the collating sequence. S1
      *> starts as spaces: STRING fills only the positions it reaches.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SCOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "W85SCIX.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY FILE STATUS IS FS.
           SELECT SF ASSIGN TO "W85SCSR.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  IX.
       01  IX-REC.
           05  IX-KEY  PIC X(2).
           05  IX-VAL  PIC X(2).
       SD  SF.
       01  SF-REC      PIC 99.
       WORKING-STORAGE SECTION.
       77  FS          PIC XX.
       77  ONE         PIC 9 VALUE 1.
       77  N           PIC 9(4) VALUE 10.
       77  S1          PIC X(6) VALUE SPACES.
       77  S2          PIC X(3).
       77  S3          PIC X(3).
       77  U1          PIC X(4) VALUE "XY,Z".
       01  TB.
           05  TE      PIC X OCCURS 3 TIMES INDEXED BY TX.
       01  N-E PIC ZZZ9.
       01  SF-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           MOVE "ABC" TO TB.
           IF ONE = 1
               ADD 1 TO N ON SIZE ERROR
               DISPLAY "ERR" END-ADD
               MOVE N TO N-E
               DISPLAY "END-ADD " N-E
               MULTIPLY 2 BY N ON SIZE ERROR
               DISPLAY "ERR"
               END-MULTIPLY
               MOVE N TO N-E
               DISPLAY "END-MULTIPLY " N-E
               SET TX TO 1
               SEARCH TE
                   WHEN TE (TX) = "Q"
                   DISPLAY "ERR"
               END-SEARCH
               DISPLAY "END-SEARCH"
               CALL "W85SCSB" ON OVERFLOW
               DISPLAY "ERR" END-CALL
               DISPLAY "END-CALL"
               PERFORM 2 TIMES ADD 1 TO N END-PERFORM
               MOVE N TO N-E
               DISPLAY "END-PERFORM " N-E
               COMPUTE N = N + 1 ON SIZE ERROR
               DISPLAY "ERR"
               END-COMPUTE
               MOVE N TO N-E
               DISPLAY "END-COMPUTE " N-E
               STRING "AB" "CD" DELIMITED BY SIZE INTO S1
                   ON OVERFLOW
                   DISPLAY "ERR" END-STRING
               DISPLAY "END-STRING " S1
               SUBTRACT 1 FROM N ON SIZE ERROR
               DISPLAY "ERR"
               END-SUBTRACT
               MOVE N TO N-E
               DISPLAY "END-SUBTRACT " N-E
               DIVIDE 2 INTO N ON SIZE ERROR
               DISPLAY "ERR"
               END-DIVIDE
               MOVE N TO N-E
               DISPLAY "END-DIVIDE " N-E
               UNSTRING U1 DELIMITED BY "," INTO S2 S3
                   ON OVERFLOW
                   DISPLAY "ERR" END-UNSTRING
               DISPLAY "END-UNSTRING " S2 S3
               EVALUATE N WHEN 0
               DISPLAY "ERR" END-EVALUATE
               DISPLAY "END-EVALUATE"
               IF N = 0
               DISPLAY "ERR" END-IF
               DISPLAY "END-IF"
           END-IF.
           PERFORM FILES.
           SORT SF ON ASCENDING KEY SF-REC
               INPUT PROCEDURE IS SIN OUTPUT PROCEDURE IS SOUT.
           STOP RUN.
       FILES SECTION.
       F1.
           OPEN OUTPUT IX.
           MOVE "K1V1" TO IX-REC.
           IF ONE = 1
               WRITE IX-REC INVALID KEY
               DISPLAY "ERR" END-WRITE
               DISPLAY "END-WRITE " FS
           END-IF.
           CLOSE IX.
           OPEN I-O IX.
           MOVE "K1" TO IX-KEY.
           IF ONE = 1
               START IX KEY = IX-KEY INVALID KEY
               DISPLAY "ERR"
               END-START
               DISPLAY "END-START " FS
               READ IX NEXT AT END
               DISPLAY "ERR" END-READ
               DISPLAY "END-READ " IX-REC
               MOVE "V2" TO IX-VAL
               REWRITE IX-REC INVALID KEY
               DISPLAY "ERR" END-REWRITE
               DISPLAY "END-REWRITE " FS
               MOVE "K1" TO IX-KEY
               DELETE IX INVALID KEY
               DISPLAY "ERR" END-DELETE
               DISPLAY "END-DELETE " FS
           END-IF.
           CLOSE IX.
       SIN SECTION.
       SI1.
           MOVE 22 TO SF-REC. RELEASE SF-REC.
           MOVE 11 TO SF-REC. RELEASE SF-REC.
       SOUT SECTION.
       SO1.
           IF ONE = 1
               RETURN SF AT END
               DISPLAY "ERR" END-RETURN
               MOVE SF-REC TO SF-E
               DISPLAY "END-RETURN " SF-E
           END-IF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SCSB.
       PROCEDURE DIVISION.
       T1.
           EXIT PROGRAM.
       END PROGRAM W85SCSB.
       END PROGRAM W85SCOP.
