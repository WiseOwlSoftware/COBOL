      *>--- conformance-case
      *> id: sort-key-ends-at-the-minimum-record-size
      *> rules: [1985-SR-XI.4.4.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.3 SR4f: with variable length records "all the
      *> data items identified by key data-names must be contained
      *> within the first x character positions of the record, where x
      *> equals the minimum record size specified for the file
      *> referenced by file-name-1." The minimum is 8 and the key takes
      *> positions 5 to 8, so it ends exactly at x. SR4d: the key is
      *> described in S1 only, and "the same character positions" are
      *> the key of the records released as L1. Each record has every
      *> character stored before its RELEASE.
      *> DERIVATION: released in the order KEY3 (8 characters), KEY1
      *> (16), KEY2 (8), KEY0 (16); returned in the order of the key:
      *> KEY0, KEY1, KEY2, KEY3. The first four characters are in
      *> another order. The program names its collating sequence,
      *> STANDARD-1.
      *> Fails if: the key that ends at x is refused, the key is not
      *> taken from a record of the other description, or a short
      *> record is sorted without its key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SKEYATMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SKEYATMN.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SW RECORD IS VARYING IN SIZE FROM 8 TO 16 CHARACTERS.
       01  S1.
           05  SA PIC X(4).
           05  SK PIC X(4).
       01  L1.
           05  LA PIC X(8).
           05  LB PIC X(8).
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SW ON ASCENDING KEY SK
               INPUT PROCEDURE IS IP
               OUTPUT PROCEDURE IS OP.
           STOP RUN.
       IP.
           MOVE "CCCCKEY3" TO S1.
           RELEASE S1.
           MOVE "DDDDKEY1ABCDEFGH" TO L1.
           RELEASE L1.
           MOVE "AAAAKEY2" TO S1.
           RELEASE S1.
           MOVE "BBBBKEY0IJKLMNOP" TO L1.
           RELEASE L1.
       OP.
           PERFORM RETURN-ONE UNTIL EOF-SW = "Y".
       RETURN-ONE.
           RETURN SW AT END MOVE "Y" TO EOF-SW.
           IF EOF-SW = "N"
               IF SK = "KEY0" OR SK = "KEY1"
                   DISPLAY SK " " L1
               ELSE
                   DISPLAY SK " " S1.
