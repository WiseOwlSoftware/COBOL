      *>--- conformance-case
      *> id: pb325-start-random-access-control
      *> rules: [GR-14.9.27.4-8, SR-14.9.41.3-1, 2014-GR-14.9.26.3-6,
      *>    2014-SR-14.9.37.2-1, 2002-SR-14.8.37.2-1,
      *>    1985-SR-IX.4.7.3-1, SR-14.9.41.3-2, 2014-SR-14.9.37.2-2,
      *>    2002-SR-14.8.37.2-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb325-start-random-access: the access mode of the
      *> file is dynamic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB325STRTRND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXR ASSIGN TO "pb325strtrnd-x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IXR-KEY.
           SELECT RLR ASSIGN TO "pb325strtrnd-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RLR-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXR.
       01 IXR-REC.
          05 IXR-KEY PIC X(4).
          05 IXR-VAL PIC X(4).
       FD RLR.
       01 RLR-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 RLR-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXR
           CLOSE IXR
           OPEN INPUT IXR.
           START IXR KEY IS EQUAL TO IXR-KEY INVALID KEY CONTINUE
               END-START.
           CLOSE IXR.
           DISPLAY "DONE"
           STOP RUN.
