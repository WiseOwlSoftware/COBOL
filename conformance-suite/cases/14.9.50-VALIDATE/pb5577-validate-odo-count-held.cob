      *>--- conformance-case
      *> id: pb5577-validate-odo-count-held
      *> rules: [GR-14.9.50.4-7, 2014-GR-14.9.46.3-7,
      *>    2002-GR-14.8.46.3-7, 2014-GR-14.9.46.3-4, GR-14.9.50.4-4,
      *>    2002-GR-14.8.46.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.50.4 GR7c: the DEPENDING item "is evaluated as
      *> soon as the clause is encountered during the format validation
      *> stage", and its value "establishes, for this and all subsequent
      *> stages of processing of the current VALIDATE statement, the
      *> number of occurrences".
      *>   - REC: N-IN is 2 when stage one meets CELL, so MOVE "41234"
      *>     left REC "412" and CELL has 2 occurrences. Stage two moves
      *>     HDR (4) into N-IN before it reaches CELL, and still
      *>     distributes 2 occurrences: OUT-G 12999, N-IN 4.
      *>     §2023:14.9.50.4 GR4: each stage is executed for all the
      *>     elements before the next one. A compiler that distributes
      *>     HDR before it checks CELL has the count 4 and stores
      *>     something in occurrences 3 and 4 of OUT-T too.
      *>   - REC2: GRP's PRESENT WHEN is false, so stage one never meets
      *>     D's OCCURS clause and M-IN (9, past D's maximum 5) is never
      *>     evaluated: no EC-BOUND-ODO, nothing distributed (OUT-D 0).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VODOH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N-IN          PIC 9 VALUE 2.
       01  OUT-G.
           05  OUT-T     PIC 9 OCCURS 5.
       01  REC.
           05  HDR       PIC 9 DESTINATION N-IN.
           05  CELL OCCURS 1 TO 5 DEPENDING ON N-IN VARYING K.
               10  C     PIC 9 DESTINATION OUT-T(K).
       01  M-IN          PIC 9 VALUE 9.
       01  FLAG          PIC 9 VALUE 0.
       01  REC2.
           05  GRP PRESENT WHEN FLAG = 1.
               10  D OCCURS 1 TO 5 DEPENDING ON M-IN PIC 9
                     DESTINATION OUT-D.
       01  OUT-D         PIC 9 VALUE 0.
       01  N-IN-E PIC X.
       01  OUT-D-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "41234" TO REC
           MOVE ALL "9" TO OUT-G
           VALIDATE REC
           MOVE N-IN TO N-IN-E
           DISPLAY "N-IN " N-IN-E " OUT-G " OUT-G
           >>TURN EC-BOUND-ODO CHECKING ON
           VALIDATE REC2
           MOVE OUT-D TO OUT-D-E
           DISPLAY "OUT-D " OUT-D-E
           STOP RUN.
