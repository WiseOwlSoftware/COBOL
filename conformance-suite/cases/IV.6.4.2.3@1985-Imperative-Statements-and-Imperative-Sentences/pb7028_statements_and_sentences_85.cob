      *>--- conformance-case
      *> id: pb7028_statements_and_sentences_85
      *> rules: [1985-SR-IV.6.4.2.3.1-p1, 1985-SR-IV.6.4.2.2.2-p1,
      *>    1985-SR-IV.6.4.1.2-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:IV.6.4.2.3.1 (cite.py: OK): "An
      *> imperative statement may consist of a sequence of imperative
      *> statements, each possibly separated from the next by a
      *> separator." and "Whenever 'imperative-statement' appears in
      *> the general format of statements, 'imperative-statement'
      *> refers to that sequence of consecutive imperative statements
      *> that must be ended by a period or by any phrase associated
      *> with a statement containing that 'imperative-statement'." An
      *> imperative statement "is a conditional statement that is
      *> delimited by its explicit scope terminator (delimited scope
      *> statement)". §1985:IV.6.4.2.2.2 p1 (cite.py: OK): "A compiler
      *> directing sentence is a single compiler directing statement
      *> terminated by the separator period." §1985:IV.6.4.1.2 p4
      *> (cite.py: OK): "A statement is a syntactically valid
      *> combination of words, literals, and separators beginning with
      *> a COBOL verb."
      *> The program has a REPLACE sentence (a compiler directing
      *> statement ended by its period) and REPLACE OFF as another.
      *> ADD 99 TO N overflows the two-digit item N (5 + 99 = 104), so
      *> the ON SIZE ERROR phrase holds a sequence of three imperative
      *> statements (two MOVEs and a DISPLAY, separated by a space, a
      *> comma and a semicolon) and a delimited-scope IF ... END-IF,
      *> and the sequence ends at the NOT ON SIZE ERROR phrase. The
      *> second ADD (N still holds 5 after the failed one, a size
      *> error leaving the receiving item unchanged) does not
      *> overflow: the NOT ON SIZE ERROR phrase runs.
      *> Derivation: A: after the first ADD the receiving item is
      *> unchanged (§1985:VI.6.4.2 p2, cite.py: OK: "the values of the
      *> affected resultant identifiers remain unchanged from the
      *> values they had before execution of the arithmetic
      *> statement"), the MOVEs set R1 to S and R2 to E, and the
      *> DISPLAY shows A SE. B: the nested IF, delimited by END-IF,
      *> finds R1 equal S and shows B NESTED. The NOT ON SIZE ERROR
      *> phrase of the first ADD does not run. C: ADD 1 TO N gives 6,
      *> no size error, so C OK shows. D: after REPLACE ==RPLC== BY
      *> ==R1==. the word RPLC means R1, which shows S, so D S.
      *> How it can fail: a compiler that ends the imperative sequence
      *> at the first separator, runs the NOT ON SIZE ERROR phrase,
      *> ignores the REPLACE sentence's period, or applies the REPLACE
      *> after REPLACE OFF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028STS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 99 VALUE 5.
       01  R1 PIC X VALUE SPACE.
       01  R2 PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           REPLACE ==RPLC== BY ==R1==.
           ADD 99 TO N
               ON SIZE ERROR
                   MOVE "S" TO R1, MOVE "E" TO R2; DISPLAY "A " R1 R2
                   IF R1 = "S" DISPLAY "B NESTED" END-IF
               NOT ON SIZE ERROR
                   DISPLAY "A NOT"
           END-ADD.
           ADD 1 TO N
               ON SIZE ERROR DISPLAY "C SIZE"
               NOT ON SIZE ERROR DISPLAY "C OK"
           END-ADD.
           DISPLAY "D " RPLC.
           REPLACE OFF.
           STOP RUN.
