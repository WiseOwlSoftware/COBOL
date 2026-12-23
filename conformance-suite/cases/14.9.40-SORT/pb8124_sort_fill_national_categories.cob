      *>--- conformance-case
      *> id: pb8124_sort_fill_national_categories
      *> rules: [GR-14.9.40.4-7, 2002-GR-14.8.36.3-6,
      *>    2014-GR-14.9.36.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8124. ISO 14.9.40.4 GR7 a) (2002 14.8.36.3 GR6 a),
      *> 2014 14.9.36.3 GR7 a)): the one record description of each
      *> USING file is an elementary item of usage national and of
      *> category numeric-edited (UE), boolean (UB) or numeric (UN),
      *> so the 4-byte record is filled to the 6 bytes of the sort
      *> record with a national space, 000 032 in UTF-16BE. Each byte
      *> is shown as its ordinal position less 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8124FN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB8124SY.TMP".
           SELECT UE ASSIGN TO "PB8124UE.DAT".
           SELECT UB ASSIGN TO "PB8124UB.DAT".
           SELECT UN ASSIGN TO "PB8124UN.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X(6).
       FD UE.
       01 UER PIC Z9 USAGE NATIONAL.
       FD UB.
       01 UBR PIC 1(2) USAGE NATIONAL.
       FD UN.
       01 UNR PIC 9(2) USAGE NATIONAL.
       WORKING-STORAGE SECTION.
       01 I PIC 99.
       01 B PIC 999.
       01 BX REDEFINES B PIC XXX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT UE. MOVE 7 TO UER. WRITE UER. CLOSE UE.
           OPEN OUTPUT UB. MOVE B"10" TO UBR. WRITE UBR. CLOSE UB.
           OPEN OUTPUT UN. MOVE 42 TO UNR. WRITE UNR. CLOSE UN.
           SORT SW ASCENDING KEY SR USING UE OUTPUT PROCEDURE SHOW.
           SORT SW ASCENDING KEY SR USING UB OUTPUT PROCEDURE SHOW.
           SORT SW ASCENDING KEY SR USING UN OUTPUT PROCEDURE SHOW.
           STOP RUN.
       SHOW.
           RETURN SW AT END CONTINUE
           NOT AT END
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > 6
                   COMPUTE B = FUNCTION ORD (SR (I:1)) - 1
                   DISPLAY BX
               END-PERFORM
           END-RETURN.
