      *>--- conformance-case
      *> id: e85-fd-optional-words-omitted-rel-idx
      *> rules: [1985-FMT-VIII.3.2.2, 1985-FMT-IX.3.2.2,
      *>    1985-FMT-X.4.2.2]
      *> accept: [85]
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §1985:VIII.3.2.2 and §1985:IX.3.2.2, the general format of the
      *> file description entry: CONTAINS, CHARACTERS, IS, ARE, IN, SIZE,
      *> FROM and ON are optional words. Six relative files (LA to LF)
      *> and six indexed files (XA to XF) write the clauses without them.
      *> LA, XA: BLOCK 24, RECORD 6, LABEL RECORD, VALUE OF with a
      *> literal, DATA RECORD.
      *> LB, XB: BLOCK 2 TO 4 RECORDS, RECORD VARYING 3 TO 8 DEPENDING N,
      *> LABEL RECORDS, VALUE OF with a data-name, DATA RECORDS with two
      *> names.
      *> LC, XC: RECORD VARYING without the TO phrase; LD, XD: without
      *> the FROM and the DEPENDING ON phrase; LF, XF: with no phrase.
      *> LE, XE: RECORD 5 TO 9, the sizes of the smallest and of the
      *> largest record (§1985:VII.3.8.4 GR14); one of each is written.
      *> Each file is written and read back: a file with DEPENDING gives
      *> the length of the record back in N (4 and 5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DFDW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LA ASSIGN TO "S7DFDLA.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT LB ASSIGN TO "S7DFDLB.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT LC ASSIGN TO "S7DFDLC.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT LD ASSIGN TO "S7DFDLD.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT LE ASSIGN TO "S7DFDLE.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT LF ASSIGN TO "S7DFDLF.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT XA ASSIGN TO "S7DFDXA.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS XA-K.
           SELECT XB ASSIGN TO "S7DFDXB.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS XB-K.
           SELECT XC ASSIGN TO "S7DFDXC.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS XC-K.
           SELECT XD ASSIGN TO "S7DFDXD.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS XD-K.
           SELECT XE ASSIGN TO "S7DFDXE.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS XE-K.
           SELECT XF ASSIGN TO "S7DFDXF.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS XF-K.
       DATA DIVISION.
       FILE SECTION.
       FD  LA
           BLOCK 24
           RECORD 6
           LABEL RECORD STANDARD
           VALUE OF SUITE-LABEL-ITEM
               "S7DFDLA.DAT"
           DATA RECORD LA-R.
       01  LA-R PIC X(6).
       FD  LB
           BLOCK 2 TO 4 RECORDS
           RECORD VARYING 3 TO 8 DEPENDING N
           LABEL RECORDS STANDARD
           VALUE OF SUITE-LABEL-ITEM-2 WVOL
           DATA RECORDS LB-R LB-S.
       01  LB-R PIC X(8).
       01  LB-S PIC X(8).
       FD  LC
           RECORD VARYING FROM 3 DEPENDING N.
       01  LC-R PIC X(8).
       FD  LD
           RECORD VARYING TO 6.
       01  LD-R PIC X(6).
       FD  LE
           RECORD 5 TO 9.
       01  LE-R PIC X(5).
       01  LE-S PIC X(9).
       FD  LF
           RECORD VARYING.
       01  LF-R PIC X(6).
       FD  XA
           BLOCK 24
           RECORD 6
           LABEL RECORD STANDARD
           VALUE OF SUITE-LABEL-ITEM
               "S7DFDXA.DAT"
           DATA RECORD XA-R.
       01  XA-R.
           05 XA-K PIC X(2).
           05 XA-V PIC X(4).
       FD  XB
           BLOCK 2 TO 4 RECORDS
           RECORD VARYING 3 TO 8 DEPENDING N
           LABEL RECORDS STANDARD
           VALUE OF SUITE-LABEL-ITEM-2 WVOL
           DATA RECORDS XB-R XB-S.
       01  XB-R.
           05 XB-K PIC X(2).
           05 XB-V PIC X(6).
       01  XB-S PIC X(8).
       FD  XC
           RECORD VARYING FROM 3 DEPENDING N.
       01  XC-R.
           05 XC-K PIC X(2).
           05 XC-V PIC X(6).
       FD  XD
           RECORD VARYING TO 6.
       01  XD-R.
           05 XD-K PIC X(2).
           05 XD-V PIC X(4).
       FD  XE
           RECORD 5 TO 9.
       01  XE-R.
           05 XE-K PIC X(2).
           05 XE-V PIC X(3).
       01  XE-S PIC X(9).
       FD  XF
           RECORD VARYING.
       01  XF-R.
           05 XF-K PIC X(2).
           05 XF-V PIC X(4).
       WORKING-STORAGE SECTION.
       01  WVOL PIC X(6) VALUE "VOL-85".
       01  N PIC 9.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT LA LB LC LD LE LF.
           MOVE "LA3456" TO LA-R.
           WRITE LA-R INVALID KEY DISPLAY "LA INVALID".
           MOVE 4 TO N.
           MOVE "LB34" TO LB-R.
           WRITE LB-R INVALID KEY DISPLAY "LB INVALID".
           MOVE 5 TO N.
           MOVE "LC345" TO LC-R.
           WRITE LC-R INVALID KEY DISPLAY "LC INVALID".
           MOVE "LD3456" TO LD-R.
           WRITE LD-R INVALID KEY DISPLAY "LD INVALID".
           MOVE "LE345" TO LE-R.
           WRITE LE-R INVALID KEY DISPLAY "LE INVALID".
           MOVE "LF3456789" TO LE-S.
           WRITE LE-S INVALID KEY DISPLAY "LE INVALID".
           MOVE "LF3456" TO LF-R.
           WRITE LF-R INVALID KEY DISPLAY "LF INVALID".
           CLOSE LA LB LC LD LE LF.
           OPEN INPUT LA LB LC LD LE LF.
           READ LA AT END DISPLAY "LA END".
           DISPLAY LA-R.
           MOVE 0 TO N.
           READ LB AT END DISPLAY "LB END".
           MOVE N TO N-E.
           DISPLAY N-E " " LB-R (1:N).
           MOVE 0 TO N.
           READ LC AT END DISPLAY "LC END".
           MOVE N TO N-E.
           DISPLAY N-E " " LC-R (1:N).
           READ LD AT END DISPLAY "LD END".
           DISPLAY LD-R.
           READ LE AT END DISPLAY "LE END".
           DISPLAY LE-R.
           READ LE AT END DISPLAY "LE END".
           DISPLAY LE-S.
           READ LF AT END DISPLAY "LF END".
           DISPLAY LF-R.
           CLOSE LA LB LC LD LE LF.
           OPEN OUTPUT XA XB XC XD XE XF.
           MOVE "XA3456" TO XA-R.
           WRITE XA-R INVALID KEY DISPLAY "XA INVALID".
           MOVE 4 TO N.
           MOVE "XB34" TO XB-R.
           WRITE XB-R INVALID KEY DISPLAY "XB INVALID".
           MOVE 5 TO N.
           MOVE "XC345" TO XC-R.
           WRITE XC-R INVALID KEY DISPLAY "XC INVALID".
           MOVE "XD3456" TO XD-R.
           WRITE XD-R INVALID KEY DISPLAY "XD INVALID".
           MOVE "XE345" TO XE-R.
           WRITE XE-R INVALID KEY DISPLAY "XE INVALID".
           MOVE "XF3456789" TO XE-S.
           WRITE XE-S INVALID KEY DISPLAY "XE INVALID".
           MOVE "XF3456" TO XF-R.
           WRITE XF-R INVALID KEY DISPLAY "XF INVALID".
           CLOSE XA XB XC XD XE XF.
           OPEN INPUT XA XB XC XD XE XF.
           READ XA AT END DISPLAY "XA END".
           DISPLAY XA-R.
           MOVE 0 TO N.
           READ XB AT END DISPLAY "XB END".
           MOVE N TO N-E.
           DISPLAY N-E " " XB-R (1:N).
           MOVE 0 TO N.
           READ XC AT END DISPLAY "XC END".
           MOVE N TO N-E.
           DISPLAY N-E " " XC-R (1:N).
           READ XD AT END DISPLAY "XD END".
           DISPLAY XD-R.
           READ XE AT END DISPLAY "XE END".
           DISPLAY XE-R.
           READ XE AT END DISPLAY "XE END".
           DISPLAY XE-S.
           READ XF AT END DISPLAY "XF END".
           DISPLAY XF-R.
           CLOSE XA XB XC XD XE XF.
           STOP RUN.
