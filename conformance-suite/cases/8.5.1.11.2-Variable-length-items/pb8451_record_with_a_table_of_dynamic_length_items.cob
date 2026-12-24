      *>--- conformance-case
      *> id: pb8451_record_with_a_table_of_dynamic_length_items
      *> rules: [GR-8.5.1.11.2-p1, GR-14.9.25.4-9]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8451: WRITE FROM and READ INTO of a variable-length
      *> group whose dynamic-capacity table has elements that hold
      *> only dynamic-length items. Each is the group MOVE of ISO
      *> 14.9.25.4 GR9, between that table and the fixed table of the
      *> file's record.
      *>
      *> 1  the file status of the WRITE.
      *> 2  the file status of the READ, and the record's items.
      *> 3  the items of the group, which was changed before the READ:
      *>    the table has its two elements again (14.6.9.2).
      *> 4  the next READ finds the end of the file, so its implicit
      *>    move is not done (14.9.30.4 GR5) and the group keeps its
      *>    content.
      *>
      *> The group is in turn a plain record, an external one and one
      *> whose address is taken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8451F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb8451f.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD VARYING.
       01 FR.
          05 T OCCURS 2.
             10 D PIC X DYNAMIC LENGTH LIMIT 5.
          05 K PIC X.
       WORKING-STORAGE SECTION.
       01 S1 TYPEDEF.
          05 T OCCURS DYNAMIC CAPACITY IN C FROM 1.
             10 D PIC X DYNAMIC LENGTH.
          05 K PIC X.
       01 P1 TYPE S1.
       01 E1 EXTERNAL TYPE S1.
       01 R1 TYPE S1.
       01 PT USAGE POINTER.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PT TO ADDRESS OF R1.
           DISPLAY "PLAIN".
           MOVE "ab" TO D OF P1 (1). MOVE "c" TO D OF P1 (2).
           MOVE "k" TO K OF P1.
           OPEN OUTPUT F. WRITE FR FROM P1.
           DISPLAY "1 " FS. CLOSE F.
           SET C OF P1 TO 1. MOVE "zzz" TO D OF P1 (1).
           MOVE "y" TO K OF P1.
           OPEN INPUT F. READ F INTO P1.
           DISPLAY "2 " FS " " D OF FR (1) "," D OF FR (2) "," K OF FR.
           DISPLAY "3 " D OF P1 (1) "," D OF P1 (2) "," K OF P1 "," P1.
           MOVE "old" TO D OF P1 (1).
           READ F INTO P1 AT END DISPLAY "4 AT END " FS.
           DISPLAY "4 " D OF P1 (1) "," D OF P1 (2) "," K OF P1 "," P1.
           CLOSE F.
           DISPLAY "EXTERNAL".
           MOVE "ab" TO D OF E1 (1). MOVE "c" TO D OF E1 (2).
           MOVE "k" TO K OF E1.
           OPEN OUTPUT F. WRITE FR FROM E1.
           DISPLAY "1 " FS. CLOSE F.
           SET C OF E1 TO 1. MOVE "zzz" TO D OF E1 (1).
           MOVE "y" TO K OF E1.
           OPEN INPUT F. READ F INTO E1.
           DISPLAY "2 " FS " " D OF FR (1) "," D OF FR (2) "," K OF FR.
           DISPLAY "3 " D OF E1 (1) "," D OF E1 (2) "," K OF E1 "," E1.
           MOVE "old" TO D OF E1 (1).
           READ F INTO E1 AT END DISPLAY "4 AT END " FS.
           DISPLAY "4 " D OF E1 (1) "," D OF E1 (2) "," K OF E1 "," E1.
           CLOSE F.
           DISPLAY "ADDRESS OF".
           MOVE "ab" TO D OF R1 (1). MOVE "c" TO D OF R1 (2).
           MOVE "k" TO K OF R1.
           OPEN OUTPUT F. WRITE FR FROM R1.
           DISPLAY "1 " FS. CLOSE F.
           SET C OF R1 TO 1. MOVE "zzz" TO D OF R1 (1).
           MOVE "y" TO K OF R1.
           OPEN INPUT F. READ F INTO R1.
           DISPLAY "2 " FS " " D OF FR (1) "," D OF FR (2) "," K OF FR.
           DISPLAY "3 " D OF R1 (1) "," D OF R1 (2) "," K OF R1 "," R1.
           MOVE "old" TO D OF R1 (1).
           READ F INTO R1 AT END DISPLAY "4 AT END " FS.
           DISPLAY "4 " D OF R1 (1) "," D OF R1 (2) "," K OF R1 "," R1.
           CLOSE F.
           STOP RUN.
