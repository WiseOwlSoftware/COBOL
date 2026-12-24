      *>--- conformance-case
      *> id: FMT-13_4_2
      *> rules: [FMT-13.4.2, 2014-FMT-13.2.1, 2014-FMT-13.4.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.4.2 (§2014:13.4.1): each file description entry and
      *> each sort-merge file description entry is followed by constant
      *> entries, record description entries and type declaration
      *> entries, any of them, in any order. After the FD stand a type,
      *> a record, and a constant; after the SD a constant, a record
      *> made with the type of the FD, and another type. The records
      *> belong to the files: OUT-FILE gives its record back and the
      *> SORT statement those of SRT-FILE by the numeric key.
      *> Fails if one of the three entries is refused after an FD or an
      *> SD, or is not usable: 3 + 4 is made of the two constants.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "FSECOUT".
           SELECT SRT-FILE ASSIGN TO "FSECSRT".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  NAME-T TYPEDEF PIC X(5).
       01  OUT-REC PIC X(10).
       01  K-COUNT CONSTANT AS 3.
       SD  SRT-FILE.
       01  K-MORE CONSTANT AS 4.
       01  SRT-REC.
           05 SRT-KEY  PIC 9.
           05 SRT-NAME TYPE NAME-T.
       01  FLAG-T TYPEDEF PIC X.
       WORKING-STORAGE SECTION.
       01  EOF-FLAG TYPE FLAG-T.
       01  K-SUM PIC 99.
       01  K-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SRT-FILE ON ASCENDING KEY SRT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           ADD K-COUNT K-MORE GIVING K-SUM
           MOVE K-SUM TO K-E
           DISPLAY "SUM " K-E
           OPEN OUTPUT OUT-FILE
           MOVE "OUT RECORD" TO OUT-REC
           WRITE OUT-REC
           CLOSE OUT-FILE
           OPEN INPUT OUT-FILE
           READ OUT-FILE AT END DISPLAY "NO RECORD" END-READ
           DISPLAY OUT-REC
           CLOSE OUT-FILE
           STOP RUN.
       IN-PROC.
           MOVE 3 TO SRT-KEY
           MOVE "GAMMA" TO SRT-NAME
           RELEASE SRT-REC
           MOVE 1 TO SRT-KEY
           MOVE "ALPHA" TO SRT-NAME
           RELEASE SRT-REC
           MOVE 2 TO SRT-KEY
           MOVE "BETA " TO SRT-NAME
           RELEASE SRT-REC.
       OUT-PROC.
           MOVE "N" TO EOF-FLAG
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRT-FILE
                   AT END
                       MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       DISPLAY SRT-REC
               END-RETURN
           END-PERFORM.
