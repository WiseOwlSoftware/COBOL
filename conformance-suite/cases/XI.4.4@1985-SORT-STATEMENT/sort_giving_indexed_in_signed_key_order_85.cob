      *>--- conformance-case
      *> id: sort_giving_indexed_in_signed_key_order_85
      *> rules: [1985-GR-XI.4.4.4-12]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.4 GR12b: the sorted records are written "as if a
      *> WRITE statement without any optional phrases had been
      *> executed"; GR12c: the file ends with the implicit CLOSE.
      *> §1985:IX.1.3.4: '21' is a sequence error of an indexed file.
      *> The sort key is numeric, so -100 comes before -5, 5 and 7. The
      *> record key is alphanumeric: "-005", "+005" and "+007" are all
      *> below "-100" in the native sequences of ASCII and of EBCDIC. So
      *> the first WRITE is successful, and the other three are not.
      *> No rule ends the SORT there: the USE procedure of IDU runs for
      *> each, and the CLOSE leaves '00' in both FILE STATUS items.
      *> Fails if the SORT ends at the first WRITE that is not
      *> successful, if a record is written out of sequence, or if a
      *> FILE STATUS item keeps the status of a WRITE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGIVSK85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX ASSIGN TO "sgiv85x.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL RECORD KEY IS X-KEY
               FILE STATUS IS XS.
           SELECT IDU ASSIGN TO "sgiv85u.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL RECORD KEY IS U-KEY
               FILE STATUS IS US.
           SELECT SW ASSIGN TO "sgiv85w.dat".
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
