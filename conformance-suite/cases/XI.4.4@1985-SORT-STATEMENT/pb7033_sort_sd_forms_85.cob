      *>--- conformance-case
      *> id: pb7033_sort_sd_forms_85
      *> rules: [1985-SR-XI.4.4.3-2, 1985-SR-XI.4.4.3-6,
      *>     1985-SR-XI.4.4.3-9, 1985-SR-XI.3.2.3-1, 1985-SR-XI.3.1.1-p1,
      *>     1985-SR-XI.2.3.3-2, 1985-GR-XI.2.3.1-p1, 1985-SR-XI.2.5.3-1,
      *>     1985-SR-XI.2.5.3-2, 1985-SR-XI.2.5.3-3, 1985-SR-XI.2.5.3-4,
      *>     1985-GR-XI.1.2.1-p1, 1985-FMT-XI.3.2.2, 1985-FMT-XI.4.4.2,
      *>     1985-FMT-XI.2.4.2, 1985-GR-XI.4.4.4-12, 1985-FMT-XI.2.5.2, 1985-GR-XI.1.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.2.3.3 SR2: after the file-name of a sort file "only
      *> the
      *> ASSIGN clause is permitted to follow file-name-1 in the
      *> FILE-CONTROL paragraph": S1 to S6 carry ASSIGN alone.
      *> §1985:XI.3.2.3 SR1 and XI.3.1.1: the SD level indicator
      *> precedes
      *> each sort file-name, and the clauses of the SD entry are RECORD
      *> and DATA RECORDS in the forms of §1985:XI.3.2.2, written in
      *> turn: CONTAINS integer CHARACTERS, IS VARYING IN SIZE FROM TO
      *> CHARACTERS DEPENDING ON, VARYING with DEPENDING and without IS
      *> IN SIZE or ON, IS VARYING IN SIZE TO integer, CONTAINS integer
      *> TO integer, RECORD integer; DATA RECORD IS, DATA RECORDS ARE,
      *> DATA RECORD without IS, and no DATA clause. §1985:XI.4.4.3 SR2
      *> and SR6: the sort file of each SORT is described by SD and the
      *> USING and GIVING files by FD. §1985:XI.2.5.3 SR1 to SR4: the
      *> SAME clauses name only files of this program's FILE-CONTROL, no
      *> external file, SORT and SORT-MERGE equivalently for S1 and S2,
      *> and the RECORD phrase for S3. SR9: no pair of files of one SORT
      *> statement is named in one SAME SORT or SAME SORT-MERGE clause,
      *> each clause naming a sort file with a file its SORT does not
      *> use. The format of §1985:XI.2.4.2 allows the words AREA and FOR
      *> to be omitted; the three clauses omit them in turn.
      *> §1985:XI.1.2.1 p1: a sort file "may be considered as an
      *> internal
      *> file which is created (RELEASE statement) from the input file,
      *> processed (SORT statement), and then made available (RETURN
      *> statement) to the output file": the first statement releases
      *> from an input procedure and returns in an output procedure.
      *> The SORT of §1985:XI.4.4.2 is written with WITH DUPLICATES IN
      *> ORDER and COLLATING SEQUENCE IS (the first), with the words
      *> WITH, IN, COLLATING and IS omitted (the SORT of S2), and with
      *> two GIVING files (the SORT of S2).
      *> §1985:XI.4.4.4: ascending order is lowest key first,
      *> descending highest first; equal keys under WITH DUPLICATES IN
      *> ORDER keep the order they were released in, here BBB01 and
      *> BBB03 after AAA02 and AAA04 in the order released.
      *> The program fixes its collating sequence, ISO-SEQ (STANDARD-1),
      *> so the nonnumeric keys compare in a sequence the program names.
      *> The statement forms of the format also vary in the words
      *> THROUGH and THRU, IS, ON and KEY, a second ON phrase, two keys
      *> under one ON phrase and two USING files: the second SORT S1
      *> sorts on K1 and K1B ascending and K1C descending, the third on
      *> K1 alone with ON and KEY left out and the words IS and THROUGH
      *> written. K1B is "0" in every record and K1C is the last digit
      *> of the tag, so the second sort puts AAA004, AAA002, BBB003 and
      *> BBB001 in that order.
      *> The legs fail if a form is refused, a sorted file is out of
      *> order, equal keys swap, or a GIVING file lacks a record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-SD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "PB7033S1".
           SELECT S2 ASSIGN TO "PB7033S2".
           SELECT S3 ASSIGN TO "PB7033S3".
           SELECT S4 ASSIGN TO "PB7033S4".
           SELECT S5 ASSIGN TO "PB7033S5".
           SELECT S6 ASSIGN TO "PB7033S6".
           SELECT IN-FILE ASSIGN TO "PB7033SI".
           SELECT OUT-FILE ASSIGN TO "PB7033SO".
           SELECT OUT-B ASSIGN TO "PB7033SP".
           SELECT X-FILE ASSIGN TO "PB7033SX".
           SELECT Y-FILE ASSIGN TO "PB7033SY".
           SELECT Z-FILE ASSIGN TO "PB7033SZ".
           SELECT W-FILE ASSIGN TO "PB7033SW".
           SELECT IN2-FILE ASSIGN TO "PB7033SJ".
       I-O-CONTROL.
           SAME SORT AREA FOR S1 X-FILE W-FILE
           SAME SORT-MERGE AREA S2 Y-FILE
           SAME RECORD S3 Z-FILE.
       DATA DIVISION.
       FILE SECTION.
       SD  S1
           RECORD CONTAINS 5 CHARACTERS
           DATA RECORD IS R1.
       01  R1.
           05  K1 PIC X(3).
           05  K1B PIC X.
           05  K1C PIC X.
       SD  S2
           RECORD IS VARYING IN SIZE FROM 3 TO 5 CHARACTERS
               DEPENDING ON LEN2
           DATA RECORDS ARE R2.
       01  R2.
           05  K2 PIC X(3).
           05  FILLER PIC X(2).
       SD  S3
           RECORD VARYING DEPENDING LEN3
           DATA RECORD R3.
       01  R3.
           05  K3 PIC X(3).
           05  FILLER PIC X(2).
       SD  S4
           RECORD IS VARYING IN SIZE TO 5 CHARACTERS.
       01  R4.
           05  K4 PIC X(3).
           05  FILLER PIC X(2).
       SD  S5
           RECORD CONTAINS 3 TO 5 CHARACTERS
           DATA RECORDS ARE R5.
       01  R5.
           05  K5 PIC X(3).
           05  FILLER PIC X(2).
       SD  S6
           RECORD 5.
       01  R6.
           05  K6 PIC X(3).
           05  FILLER PIC X(2).
       FD  IN-FILE.
       01  IN-REC PIC X(5).
       FD  OUT-FILE.
       01  OUT-REC PIC X(5).
       FD  OUT-B.
       01  OUT-B-REC PIC X(5).
       FD  X-FILE.
       01  X-REC PIC X(5).
       FD  Y-FILE.
       01  Y-REC PIC X(5).
       FD  Z-FILE.
       01  Z-REC PIC X(5).
       FD  W-FILE.
       01  W-REC PIC X(5).
       FD  IN2-FILE.
       01  IN2-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X.
       01  PFX PIC X(3).
       01  PFX1 PIC X(3) VALUE "S1A".
       01  LEN2 PIC 9(4).
       01  LEN3 PIC 9(4).
       01  WS-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           PERFORM MAKE-INPUT.
           SORT S1 ON ASCENDING KEY K1
               WITH DUPLICATES IN ORDER
               COLLATING SEQUENCE IS ISO-SEQ
               INPUT PROCEDURE IS IN1-PROC THRU IN1-END
               OUTPUT PROCEDURE IS OUT1-PROC.
           MOVE "S1B" TO PFX1.
           SORT S1 ON ASCENDING KEY K1 K1B
               ON DESCENDING KEY K1C
               INPUT PROCEDURE IS IN1-PROC THROUGH IN1-END
               OUTPUT PROCEDURE OUT1-PROC THRU OUT1-END.
           MOVE "S1C" TO PFX1.
           SORT S1 ASCENDING K1 WITH DUPLICATES IN ORDER
               INPUT PROCEDURE IN1-PROC
               OUTPUT PROCEDURE IS OUT1-PROC THROUGH OUT1-END.
           MOVE "S1A" TO PFX1.
           SORT S2 ON DESCENDING KEY K2
               DUPLICATES
               SEQUENCE ISO-SEQ
               USING IN-FILE IN2-FILE GIVING OUT-FILE OUT-B.
           MOVE "S2A" TO PFX.
           PERFORM SHOW-OUT.
           MOVE "S2B" TO PFX.
           PERFORM SHOW-OUT-B.
           SORT S3 ON DESCENDING KEY K3 USING IN-FILE GIVING OUT-FILE.
           MOVE "S3 " TO PFX.
           PERFORM SHOW-OUT.
           SORT S4 ON ASCENDING KEY K4 USING IN-FILE GIVING OUT-FILE.
           MOVE "S4 " TO PFX.
           PERFORM SHOW-OUT.
           SORT S5 ON DESCENDING KEY K5 USING IN-FILE GIVING OUT-FILE.
           MOVE "S5 " TO PFX.
           PERFORM SHOW-OUT.
           SORT S6 ON ASCENDING KEY K6 USING IN-FILE GIVING OUT-FILE.
           MOVE "S6 " TO PFX.
           PERFORM SHOW-OUT.
           STOP RUN.
       MAKE-SEC SECTION.
       MAKE-INPUT.
           OPEN OUTPUT IN-FILE.
           MOVE "CCC33" TO IN-REC.
           WRITE IN-REC.
           MOVE "AAA11" TO IN-REC.
           WRITE IN-REC.
           MOVE "BBB22" TO IN-REC.
           WRITE IN-REC.
           CLOSE IN-FILE.
           OPEN OUTPUT IN2-FILE.
           MOVE "DDD44" TO IN2-REC.
           WRITE IN2-REC.
           CLOSE IN2-FILE.
       SHOW-SEC SECTION.
       SHOW-OUT.
           OPEN INPUT OUT-FILE.
           MOVE "N" TO EOF-FLAG.
           PERFORM UNTIL EOF-FLAG = "Y"
               READ OUT-FILE AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY PFX " " OUT-REC
               END-READ
           END-PERFORM.
           CLOSE OUT-FILE.
       SHOW-OUT-B.
           OPEN INPUT OUT-B.
           MOVE "N" TO EOF-FLAG.
           PERFORM UNTIL EOF-FLAG = "Y"
               READ OUT-B AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY PFX " " OUT-B-REC
               END-READ
           END-PERFORM.
           CLOSE OUT-B.
       IN1-SEC SECTION.
       IN1-PROC.
           MOVE "BBB01" TO R1.
           RELEASE R1.
           MOVE "AAA02" TO R1.
           RELEASE R1.
           MOVE "BBB03" TO R1.
           RELEASE R1.
           MOVE "AAA04" TO R1.
           RELEASE R1.
       IN1-END.
           EXIT.
       OUT1-SEC SECTION.
       OUT1-PROC.
           MOVE "N" TO EOF-FLAG.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN S1 AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY PFX1 " " R1
               END-RETURN
           END-PERFORM.
       OUT1-END.
           EXIT.
