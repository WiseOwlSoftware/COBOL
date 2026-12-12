      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VII_2_13_2
      *> rules: [1985-FMT-VII.2.13.2]
      *> accept: [85]
      *>---
      *> §1985:VII.2.13.2 (THE SAME CLAUSE), the general format
      *>   SAME [ RECORD ] AREA FOR file-name-1 { file-name-2 } ...
      *> grants AREA and FOR as optional words (neither is underlined),
      *> with or without RECORD, and two or more file-names. The
      *> I-O-CONTROL paragraph below writes each: SAME AREA FOR F1 F2,
      *> SAME F3 F4 (AREA FOR omitted), SAME RECORD F1 F2 F5 (RECORD with
      *> AREA FOR omitted, three files, F5 additional as §1985:VII.2.13.3
      *> SR3 c allows) and SAME RECORD AREA FOR F3 F4. The program must
      *> translate and run at 85 (kb/Work PB5740: a general format is
      *> witnessed by an accepted case, never by refusals alone).
      *> §1985:VII.2.13.4 GR2: "A logical record in the SAME RECORD AREA
      *> is considered as a logical record of each file open in the
      *> output mode", so with F1 and F5 open OUTPUT, F1's record moved
      *> to is F5's (aligned on the leftmost position): SHARED [ABC][DEF],
      *> and WRITE F5-REC writes ABCDEF. F3 and F4 (one SAME AREA) are
      *> never open together (GR1) and keep their own files.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEFMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SAMEFMF1".
           SELECT F2 ASSIGN TO "SAMEFMF2".
           SELECT F3 ASSIGN TO "SAMEFMF3".
           SELECT F4 ASSIGN TO "SAMEFMF4".
           SELECT F5 ASSIGN TO "SAMEFMF5".
       I-O-CONTROL.
           SAME AREA FOR F1 F2
           SAME F3 F4
           SAME RECORD F1 F2 F5
           SAME RECORD AREA FOR F3 F4.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(6).
       FD  F2.
       01  F2-REC PIC X(6).
       FD  F3.
       01  F3-REC PIC X(6).
       FD  F4.
       01  F4-REC PIC X(6).
       FD  F5.
       01  F5-REC.
           05  F5-A PIC X(3).
           05  F5-B PIC X(3).
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT F1 F5.
           MOVE "ABCDEF" TO F1-REC.
           DISPLAY "SHARED [" F5-A "][" F5-B "]".
           WRITE F5-REC.
           CLOSE F1 F5.
           OPEN OUTPUT F3.
           MOVE "THREE" TO F3-REC.
           WRITE F3-REC.
           CLOSE F3.
           OPEN OUTPUT F4.
           MOVE "FOUR" TO F4-REC.
           WRITE F4-REC.
           CLOSE F4.
           OPEN INPUT F5.
           READ F5 AT END DISPLAY "F5 EOF".
           DISPLAY "F5 [" F5-REC "]".
           CLOSE F5.
           OPEN INPUT F3.
           READ F3 AT END DISPLAY "F3 EOF".
           DISPLAY "F3 [" F3-REC "]".
           CLOSE F3.
           OPEN INPUT F4.
           READ F4 AT END DISPLAY "F4 EOF".
           DISPLAY "F4 [" F4-REC "]".
           CLOSE F4.
           EXIT PROGRAM.
       END PROGRAM SAMEFMT.
      *>--- test
      *> id: 1985-SR-VII_2_13_3-3
      *> rules: [1985-SR-VII.2.13.3-3]
      *> portable: unverified
      *>---
      *> §1985:VII.2.13.3 SR3 (THE SAME CLAUSE). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2738 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1".
           SELECT F2 ASSIGN TO "F2".
           SELECT F3 ASSIGN TO "F3".
           SELECT F4 ASSIGN TO "F4".
       I-O-CONTROL.
           SAME AREA FOR F1 F2
           SAME AREA FOR F2 F3.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(10).
       FD  F2 LABEL RECORDS ARE STANDARD.
       01  R2 PIC X(10).
       FD  F3 LABEL RECORDS ARE STANDARD.
       01  R3 PIC X(10).
       FD  F4 LABEL RECORDS ARE STANDARD.
       01  R4 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: g85_bf07_05
      *> rules: [1985-SR-VII.2.13.3-3, 1985-GR-VII.2.13.4-2]
      *> accept: [85]
      *>---
      *> §1985:VII.2.13.3 SR3 - "More than one SAME clause may be
      *> included in the program", subject to a (a file-name in at
      *> most one SAME AREA clause), b (at most one SAME RECORD AREA
      *> clause) and c (every file-name of a SAME AREA clause that
      *> meets a SAME RECORD AREA clause is in it, and "additional
      *> file-names not appearing in that SAME AREA clause may also
      *> appear in that SAME RECORD AREA clause"). The I-O-CONTROL
      *> paragraph below holds four SAME clauses that keep all three:
      *>   SAME AREA F1 F2; SAME RECORD AREA F1 F2 F3 (c, F3 additional);
      *>   SAME AREA F4 F5; SAME RECORD AREA F4 F5 (a and b, disjoint).
      *> The program must be accepted (the SR grants the form).
      *> §1985:VII.2.13.4 GR2 - in a SAME RECORD AREA "All of these files
      *> may be in the open mode at the same time. A logical record in
      *> the SAME RECORD AREA is considered as a logical record of each
      *> file open in the output mode ... and of the most recently read
      *> file open in the input mode ... This is equivalent to an
      *> implicit redefinition of the area, i.e., records are aligned
      *> on the leftmost character position."
      *> W1 - F1 and F3 open OUTPUT together; MOVE "HELLO WORLD" to F1's
      *>   record; F3's record (two fields, 5 + 6) reads HELLO/ WORLD,
      *>   aligned on the leftmost position.
      *> W2 - WRITE F3-REC with no MOVE to it: F3 holds HELLO WORLD.
      *> R1 - F3 open INPUT and F1 open OUTPUT; F1-REC is set to all X,
      *>   then READ F3 makes the record F1's too: F1-REC shows HELLO
      *>   WORLD (unshared, it keeps the Xs); WRITE F1-REC puts it in
      *>   F1 (read back as R2). F1 and F2 (one SAME AREA) are never
      *>   open together (§1985:VII.2.13.4 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0705.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "BF0705F1".
           SELECT F2 ASSIGN TO "BF0705F2".
           SELECT F3 ASSIGN TO "BF0705F3".
           SELECT F4 ASSIGN TO "BF0705F4".
           SELECT F5 ASSIGN TO "BF0705F5".
       I-O-CONTROL.
           SAME AREA FOR F1 F2
           SAME RECORD AREA FOR F1 F2 F3
           SAME AREA FOR F4 F5
           SAME RECORD AREA FOR F4 F5.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(11).
       FD  F2.
       01  F2-REC PIC X(11).
       FD  F3.
       01  F3-REC.
           05  F3-A PIC X(5).
           05  F3-B PIC X(6).
       FD  F4.
       01  F4-REC PIC X(4).
       FD  F5.
       01  F5-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F3.
           MOVE "HELLO WORLD" TO F1-REC.
           DISPLAY "W1 [" F3-A "][" F3-B "]".
           WRITE F3-REC.
           CLOSE F1 F3.
           OPEN INPUT F3.
           READ F3 AT END DISPLAY "W2 EOF".
           DISPLAY "W2 [" F3-REC "]".
           CLOSE F3.
           OPEN INPUT F3.
           OPEN OUTPUT F1.
           MOVE ALL "X" TO F1-REC.
           READ F3 AT END DISPLAY "R1 EOF".
           DISPLAY "R1 [" F1-REC "]".
           WRITE F1-REC.
           CLOSE F1 F3.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "R2 EOF".
           DISPLAY "R2 [" F1-REC "]".
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM G85BF0705.
