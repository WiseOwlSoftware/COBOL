      *>--- conformance-case
      *> id: sort_giving_indexed_in_signed_key_order
      *> rules: [GR-14.9.40.4-15, GR-9.1.13.5-1, GR-9.1.14-4,
      *>    2002-GR-14.8.36.3-14, 2014-GR-14.9.36.3-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR15b (§2014:14.9.36.3 GR15b,
      *> §2002:14.8.36.3 GR14b): "Each record is
      *> written as if a WRITE statement without any optional phrases
      *> had been executed." GR15c: "The termination is performed as if
      *> a CLOSE statement without optional phrases had been executed."
      *> §2023:9.1.13.5 GR1: '21' when "the ascending sequence
      *> requirements for successive record key values are violated".
      *> The sort key is numeric, so -100 comes before -5, 5 and 7
      *> (§2023:14.9.40.4 GR8). The record key is alphanumeric: "-005",
      *> "+005" and "+007" are all below "-100", because the third
      *> character position of "-005" is, and "+" is below "-" in the
      *> native sequences of ASCII and of EBCDIC. So the first WRITE is
      *> successful, and each of the other three has a sequence error.
      *> An invalid key is no fatal condition, so the SORT goes on with
      *> the next record: the USE procedure of IDU runs for each of the
      *> three, not once. IDX has no USE procedure, and "control is
      *> transferred to the end of the input-output statement"
      *> (§2023:9.1.14 GR4). The CLOSE comes last, so after the SORT
      *> both FILE STATUS items hold its '00'.
      *> Fails if the SORT ends at the first WRITE that is not
      *> successful, if the USE procedure is not run for each, if a
      *> record is written out of sequence, or if a FILE STATUS item
      *> keeps the status of a WRITE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGIVSKO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX ASSIGN TO "sgivskox.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL RECORD KEY IS X-KEY
               FILE STATUS IS XS.
           SELECT IDU ASSIGN TO "sgivskou.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL RECORD KEY IS U-KEY
               FILE STATUS IS US.
           SELECT SW ASSIGN TO "sgivskow.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  IDX.
       01  X-REC.
           05 X-KEY PIC X(4).
           05 X-TAG PIC X(4).
       FD  IDU.
       01  U-REC.
           05 U-KEY PIC X(4).
           05 U-TAG PIC X(4).
       SD  SW.
       01  S-REC.
           05 S-KEY PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER.
           05 S-TAG PIC X(4).
       WORKING-STORAGE SECTION.
       01  XS PIC XX.
       01  US PIC XX.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IDU.
       U-ERR-P.
           DISPLAY "USE " US.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SORT SW ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS REL-S GIVING IDX IDU.
           DISPLAY "AFTER " XS " " US.
           OPEN INPUT IDX.
           PERFORM UNTIL EOF-SW = "Y"
               READ IDX AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY X-REC
               END-READ
           END-PERFORM.
           CLOSE IDX.
           STOP RUN.
       REL-S SECTION.
       REL-P.
           MOVE 5 TO S-KEY.
           MOVE "AAAA" TO S-TAG.
           RELEASE S-REC.
           MOVE -5 TO S-KEY.
           MOVE "BBBB" TO S-TAG.
           RELEASE S-REC.
           MOVE 7 TO S-KEY.
           MOVE "CCCC" TO S-TAG.
           RELEASE S-REC.
           MOVE -100 TO S-KEY.
           MOVE "DDDD" TO S-TAG.
           RELEASE S-REC.
