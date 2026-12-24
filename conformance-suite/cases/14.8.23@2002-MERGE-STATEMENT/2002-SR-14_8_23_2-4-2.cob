      *>--- conformance-case
      *> id: 2002-SR-14_8_23_2-4-2
      *> rules: [2002-SR-14.8.23.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.23.2 SR4 g): "If the file referenced by
      *> file-name-1 contains variable-length records, all the data
      *> items identified by key data-names shall be contained within
      *> the first x bytes of the record, where x equals the minimum
      *> record size". The records of SW are 3 to 6 characters and
      *> the two keys fill the first three. The merged records keep
      *> the sizes they had in their files (§2002:14.8.23.3 GR7b),
      *> which RETURN gives in the DEPENDING ON item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGVARY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT I1 ASSIGN TO "mrgvry1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I2 ASSIGN TO "mrgvry2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "mrgvry.srt".
       DATA DIVISION.
       FILE SECTION.
       FD I1
           RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS
           DEPENDING ON W-LEN.
       01 I1-R PIC X(6).
       FD I2
           RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS
           DEPENDING ON W-LEN.
       01 I2-R PIC X(6).
       SD SW
           RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS
           DEPENDING ON W-LEN.
       01 SW-R.
          05 SW-K1 PIC X.
          05 SW-K2 PIC X(2).
          05 SW-D PIC X(3).
       WORKING-STORAGE SECTION.
       01 W-LEN PIC 9.
       01 LEN-E PIC X.
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT I1
           MOVE "A02" TO I1-R
           MOVE 3 TO W-LEN
           WRITE I1-R
           MOVE "B01xyz" TO I1-R
           MOVE 6 TO W-LEN
           WRITE I1-R
           CLOSE I1
           OPEN OUTPUT I2
           MOVE "A01pq" TO I2-R
           MOVE 5 TO W-LEN
           WRITE I2-R
           MOVE "B02" TO I2-R
           MOVE 3 TO W-LEN
           WRITE I2-R
           CLOSE I2
           MERGE SW ON ASCENDING KEY SW-K1 SW-K2
               USING I1 I2
               OUTPUT PROCEDURE IS OUT-P
           STOP RUN.
       OUT-P.
           PERFORM UNTIL EOF-SW = "Y"
               MOVE SPACES TO SW-R
               RETURN SW
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END
                       MOVE W-LEN TO LEN-E
                       DISPLAY LEN-E " " SW-R (1:W-LEN)
               END-RETURN
           END-PERFORM.
