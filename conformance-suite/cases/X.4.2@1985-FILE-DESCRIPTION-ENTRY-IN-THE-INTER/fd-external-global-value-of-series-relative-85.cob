      *>--- conformance-case
      *> id: fd-external-global-value-of-series-relative-85
      *> rules: [1985-FMT-X.4.2.2, 1985-SR-X.4.2.3-2,
      *>    1985-FMT-VIII.3.2.2]
      *> accept: [85]
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §1985:X.4.2.3 SR2: "Format 2 is the file description entry for
      *> a relative file or an indexed file."
      *> The entry of XF writes EXTERNAL beside GLOBAL, a series in the
      *> VALUE OF clause and both record-names in the DATA RECORDS
      *> clause; the entry of GF writes the RECORD IS VARYING form with
      *> FROM, TO and DEPENDING ON, and the BLOCK clause without its
      *> optional words.
      *> XF is one file connector for the program that opens it, for the
      *> program contained in it (a global name) and for the separately
      *> compiled program that describes it again (an external file
      *> connector): each writes one record, and the first reads back
      *> all three. GF is written by the contained program and read by
      *> the containing one. Both files are relative files read by key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDRMAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "FDRXF.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS XK.
           SELECT GF ASSIGN TO "FDRGF.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS GK.
       DATA DIVISION.
       FILE SECTION.
       FD  XF
           IS EXTERNAL IS GLOBAL
           BLOCK CONTAINS 2 TO 4 RECORDS
           RECORD CONTAINS 8 CHARACTERS
           LABEL RECORDS ARE STANDARD
           VALUE OF SUITE-LABEL-ITEM IS "FDRXF.DAT"
               SUITE-LABEL-ITEM-2 IS WVOL
           DATA RECORDS ARE XR1 XR2.
       01  XR1.
           05  XR1-K PIC X(2).
           05  XR1-T PIC X(6).
       01  XR2 PIC X(8).
       FD  GF
           GLOBAL
           BLOCK 80
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
               DEPENDING ON LEN
           LABEL RECORD IS STANDARD
           DATA RECORD IS GR1.
       01  GR1.
           05  GR1-K PIC X(2).
           05  GR1-T PIC X(4).
       WORKING-STORAGE SECTION.
       01  XK EXTERNAL GLOBAL PIC 9(2).
       01  GK GLOBAL PIC 9(2).
       01  LEN GLOBAL PIC 9(2).
       01  WVOL PIC X(6) VALUE "VOL-85".
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT XF GF.
           MOVE 4 TO XK.
           MOVE "04" TO XR1-K.
           MOVE "OUTONE" TO XR1-T.
           WRITE XR1 INVALID KEY DISPLAY "INVALID".
           CALL "FDRIN".
           CALL "FDRSEP".
           CLOSE XF GF.
           OPEN INPUT XF GF.
           MOVE SPACES TO XR1 GR1.
           MOVE 4 TO XK.
           READ XF INVALID KEY DISPLAY "ABSENT".
           DISPLAY "MAIN X " XR1-K " " XR1-T.
           MOVE 8 TO XK.
           READ XF INVALID KEY DISPLAY "ABSENT".
           DISPLAY "MAIN X " XR1-K " " XR1-T.
           MOVE 9 TO XK.
           READ XF INVALID KEY DISPLAY "ABSENT".
           DISPLAY "MAIN X " XR1-K " " XR1-T.
           MOVE 7 TO GK.
           READ GF INVALID KEY DISPLAY "ABSENT".
           DISPLAY "MAIN G " GR1-K " " GR1-T.
           CLOSE XF GF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDRIN.
       PROCEDURE DIVISION.
       I-P.
           MOVE 7 TO GK.
           MOVE 6 TO LEN.
           MOVE "07" TO GR1-K.
           MOVE "GLOB" TO GR1-T.
           WRITE GR1 INVALID KEY DISPLAY "INVALID".
           MOVE "08INNERX" TO XR2.
           MOVE 8 TO XK.
           WRITE XR2 INVALID KEY DISPLAY "INVALID".
           EXIT PROGRAM.
       END PROGRAM FDRIN.
       END PROGRAM FDRMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDRSEP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "FDRXF.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS XK.
       DATA DIVISION.
       FILE SECTION.
       FD  XF
           IS EXTERNAL IS GLOBAL
           BLOCK CONTAINS 2 TO 4 RECORDS
           RECORD CONTAINS 8 CHARACTERS
           LABEL RECORDS ARE STANDARD
           VALUE OF SUITE-LABEL-ITEM IS "FDRXF.DAT"
               SUITE-LABEL-ITEM-2 IS WVOL
           DATA RECORDS ARE XR1 XR2.
       01  XR1.
           05  XR1-K PIC X(2).
           05  XR1-T PIC X(6).
       01  XR2 PIC X(8).
       WORKING-STORAGE SECTION.
       01  XK EXTERNAL PIC 9(2).
       01  WVOL PIC X(6) VALUE "VOL-85".
       PROCEDURE DIVISION.
       S-P.
           MOVE 9 TO XK.
           MOVE "09SEPONE" TO XR2.
           WRITE XR2 INVALID KEY DISPLAY "INVALID".
           EXIT PROGRAM.
       END PROGRAM FDRSEP.
