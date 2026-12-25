      *>--- conformance-case
      *> id: pb7033_sd_record_forms_85
      *> rules: [1985-FMT-XI.3.2.2, 1985-SR-XI.3.2.3-1,
      *>    1985-FMT-XI.2.4.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.3.2.3 SR1: "The level indicator SD identifies the
      *> beginning of the sort-merge file description entry and must
      *> precede file-name-1", and SR2: "The clauses which follow
      *> file-name-1 are optional". The format of §1985:XI.3.2.2 writes
      *> CONTAINS, CHARACTERS, IS, IN, SIZE, FROM, TO, ARE and IS of the
      *> DATA clause as optional words: each SD below writes some and
      *> omits others, in the forms RECORD IS VARYING IN SIZE FROM 3 TO
      *> 5
      *> CHARACTERS (A), without IS, FROM and CHARACTERS (B), without IN
      *> and TO (C), without SIZE (D), without the whole bracket (E),
      *> RECORD CONTAINS 3 TO 5 CHARACTERS with DATA RECORDS ARE (F),
      *> RECORD 3 TO 5 with DATA RECORD IS (G), with a DATA clause alone
      *> in two forms (H and I), RECORD 5 (J), RECORD CONTAINS 5
      *> CHARACTERS (K) and VARYING IN SIZE 3 TO 5 CHARACTERS without
      *> FROM (L). No RECORD clause of
      *> these varies a record size from the five characters the sorted
      *> file holds: §1985:XI.3.2.4 GR2 gives the RECORD clause the
      *> meaning it has for the Sequential I-O module.
      *> Each SORT of §1985:XI.4.4.4 sorts the two records "BBB22" and
      *> "AAA11" ascending on its key (the first three characters), so
      *> every sort file yields AAA11 then BBB22.
      *> The I-O-CONTROL paragraph of §1985:XI.2.4.2 holds no SAME
      *> clause, as its format allows.
      *> The program fixes its collating sequence, ISO-SEQ (STANDARD-1),
      *> so the nonnumeric keys compare in a sequence the program names.
      *> The legs fail if a form is refused or any sort file orders the
      *> records otherwise.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-SF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRTA ASSIGN TO "PB7033D0".
           SELECT SRTB ASSIGN TO "PB7033D1".
           SELECT SRTC ASSIGN TO "PB7033D2".
           SELECT SRTD ASSIGN TO "PB7033D3".
           SELECT SRTE ASSIGN TO "PB7033D4".
           SELECT SRTF ASSIGN TO "PB7033D5".
           SELECT SRTG ASSIGN TO "PB7033D6".
           SELECT SRTH ASSIGN TO "PB7033D7".
           SELECT SRTI ASSIGN TO "PB7033D8".
           SELECT SRTJ ASSIGN TO "PB7033D9".
           SELECT SRTK ASSIGN TO "PB7033D10".
           SELECT SRTL ASSIGN TO "PB7033D11".
           SELECT IN-FILE ASSIGN TO "PB7033DI".
           SELECT OUT-FILE ASSIGN TO "PB7033DO".
       I-O-CONTROL.
       DATA DIVISION.
       FILE SECTION.
       SD  SRTA
           RECORD IS VARYING IN SIZE FROM 3 TO 5 CHARACTERS.
       01  RCA.
           05  KYA PIC X(3).
           05  FILLER PIC X(2).
       SD  SRTB
           RECORD VARYING IN SIZE TO 5.
       01  RCB.
           05  KYB PIC X(3).
           05  FILLER PIC X(2).
       SD  SRTC
           RECORD IS VARYING SIZE FROM 3 CHARACTERS.
       01  RCC.
           05  KYC PIC X(3).
           05  FILLER PIC X(2).
       SD  SRTD
           RECORD IS VARYING IN FROM 3 TO 5 CHARACTERS.
       01  RCD.
           05  KYD PIC X(3).
           05  FILLER PIC X(2).
       SD  SRTE
           RECORD IS VARYING IN SIZE.
       01  RCE.
           05  KYE PIC X(3).
           05  FILLER PIC X(2).
       SD  SRTF
           RECORD CONTAINS 3 TO 5 CHARACTERS
           DATA RECORDS ARE RCF.
       01  RCF.
           05  KYF PIC X(3).
           05  FILLER PIC X(2).
       SD  SRTG
           RECORD 3 TO 5
           DATA RECORD IS RCG.
       01  RCG.
           05  KYG PIC X(3).
           05  FILLER PIC X(2).
       SD  SRTH
           DATA RECORD RCH.
       01  RCH.
           05  KYH PIC X(3).
           05  FILLER PIC X(2).
       SD  SRTI
           DATA RECORDS RCI.
       01  RCI.
           05  KYI PIC X(3).
           05  FILLER PIC X(2).
       SD  SRTJ
           RECORD 5.
       01  RCJ.
           05  KYJ PIC X(3).
           05  FILLER PIC X(2).
       SD  SRTK
           RECORD CONTAINS 5 CHARACTERS.
       01  RCK.
           05  KYK PIC X(3).
           05  FILLER PIC X(2).
       SD  SRTL
           RECORD IS VARYING IN SIZE 3 TO 5 CHARACTERS.
       01  RCL.
           05  KYL PIC X(3).
           05  FILLER PIC X(2).
       FD  IN-FILE.
       01  IN-REC PIC X(5).
       FD  OUT-FILE.
       01  OUT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X.
       01  PFX PIC XX.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IN-FILE.
           MOVE "BBB22" TO IN-REC.
           WRITE IN-REC.
           MOVE "AAA11" TO IN-REC.
           WRITE IN-REC.
           CLOSE IN-FILE.
           SORT SRTA ON ASCENDING KEY KYA USING IN-FILE GIVING OUT-FILE.
           MOVE "SA" TO PFX.
           PERFORM SHOW-OUT.
           SORT SRTB ON ASCENDING KEY KYB USING IN-FILE GIVING OUT-FILE.
           MOVE "SB" TO PFX.
           PERFORM SHOW-OUT.
           SORT SRTC ON ASCENDING KEY KYC USING IN-FILE GIVING OUT-FILE.
           MOVE "SC" TO PFX.
           PERFORM SHOW-OUT.
           SORT SRTD ON ASCENDING KEY KYD USING IN-FILE GIVING OUT-FILE.
           MOVE "SD" TO PFX.
           PERFORM SHOW-OUT.
           SORT SRTE ON ASCENDING KEY KYE USING IN-FILE GIVING OUT-FILE.
           MOVE "SE" TO PFX.
           PERFORM SHOW-OUT.
           SORT SRTF ON ASCENDING KEY KYF USING IN-FILE GIVING OUT-FILE.
           MOVE "SF" TO PFX.
           PERFORM SHOW-OUT.
           SORT SRTG ON ASCENDING KEY KYG USING IN-FILE GIVING OUT-FILE.
           MOVE "SG" TO PFX.
           PERFORM SHOW-OUT.
           SORT SRTH ON ASCENDING KEY KYH USING IN-FILE GIVING OUT-FILE.
           MOVE "SH" TO PFX.
           PERFORM SHOW-OUT.
           SORT SRTI ON ASCENDING KEY KYI USING IN-FILE GIVING OUT-FILE.
           MOVE "SI" TO PFX.
           PERFORM SHOW-OUT.
           SORT SRTJ ON ASCENDING KEY KYJ USING IN-FILE GIVING OUT-FILE.
           MOVE "SJ" TO PFX.
           PERFORM SHOW-OUT.
           SORT SRTK ON ASCENDING KEY KYK USING IN-FILE GIVING OUT-FILE.
           MOVE "SK" TO PFX.
           PERFORM SHOW-OUT.
           SORT SRTL ON ASCENDING KEY KYL USING IN-FILE GIVING OUT-FILE.
           MOVE "SL" TO PFX.
           PERFORM SHOW-OUT.
           STOP RUN.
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
