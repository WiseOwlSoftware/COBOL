*>--- conformance-case
*> id: pb202_odo_refmod_national_group
*> rules: [GR-13.18.38.4-8, 2014-SR-8.4.2.3.2-5, 2014-GR-13.18.38.3-8]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> kb/Work PB202 - the NATIONAL-channel twin of 85/pb202_odo_refmod_group_direction. A national group
      *> reference-modified is operated on in national positions (8.4.3.3.4 GR5a), and ISO 1989:2023 13.18.38.4
      *> GR8b applies unchanged: as a SENDING operand a depending-inside group uses only its current extent, as a
      *> RECEIVING operand "the maximum length of the group will be used".
      *>   R1 = cddd   N(4:) at count 2: 1 + 2 x 3 = 7 national positions, from position 4 to the end.
      *> RECEIVING N(1:10) at count 2 writes positions 1-10 of the 16-position maximum: the count is then 3 and the
      *> three occurrences have the nine characters; none above the count is read (its content is undefined, GR7):
      *>   R2 = 3XYZXYZXYZ
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB202ODORMNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N GROUP-USAGE NATIONAL.
          05 NM PIC 9 USAGE NATIONAL VALUE 5.
          05 NT OCCURS 1 TO 5 TIMES DEPENDING ON NM PIC N(3).
       PROCEDURE DIVISION.
       P1.
           MOVE N"ccc" TO NT (1)  MOVE N"ddd" TO NT (2)
           MOVE N"eee" TO NT (3)  MOVE N"fff" TO NT (4)
           MOVE N"ggg" TO NT (5)
           MOVE 2 TO NM
           IF N (4:) = N"cddd" DISPLAY "R1=cddd"
              ELSE DISPLAY "R1 WRONG" END-IF
           IF FUNCTION LENGTH (N (4:)) = 4 DISPLAY "R1 HAS 4"
              ELSE DISPLAY "R1 LENGTH WRONG" END-IF
           MOVE N"3XYZXYZXYZ" TO N (1:10)
           IF N = N"3XYZXYZXYZ" DISPLAY "R2=3XYZXYZXYZ"
              ELSE DISPLAY "R2 WRONG" END-IF
           STOP RUN.
