*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: message-tag-refused-ord-min-argument
*> rules: [AR-15.72.3-1]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-5 - 15.72.3 rule 1: "Argument-1 shall not be of class boolean, message-tag, object, or
      *> pointer, nor shall it be a strongly-typed group item." (cite.py --check 15.72.3 OK, rule 1.) The ORD-MIN twin of
      *> message-tag-refused-min-argument.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTORDMIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N = FUNCTION ORD-MIN(T)
           STOP RUN.
       END PROGRAM MTORDMIN.
*>--- test
*> id: stat-ord-min-zero-length-literal-argument
*> rules: [AR-15.72.3-2]
*> portable: unverified
*>---
      *> ISO §2023:15.72.3 AR2 (ORD-MIN): "Argument-1 shall not be a zero-length literal."
      *>
      *> THE ORDINAL IS THE FUNCTION'S OWN — §2023:15.72.3 orders its rules as ORD-MAX
      *> does (r1 negative class list, r2 this rule, r3 all-same-class), which is NOT
      *> the MAX/MIN order (r3), so the diagnostic must cite §2023:15.72.3 AR2 and nothing
      *> else. §2023:15.72.2's general format is `FUNCTION ORD-MIN ( { argument-1 } ... )`,
      *> so every written position is argument-1; this fixture puts the zero-length
      *> literal at POSITION 1 OF 2, the ordinal the clause names literally.
      *>
      *> WHY THE DIAGNOSTIC IS EVIDENCE FOR RULE 2. The other two rules of §2023:15.72.3
      *> cannot fire: r1's excluded classes are boolean, message-tag, object, pointer
      *> and a strongly-typed group item, and both arguments are class alphanumeric
      *> (§2023:8.5.2.1 Table 2); r3 wants one class across the list and both are
      *> alphanumeric. Rule 2 is the only rule this program violates.
      *>
      *> The legal complement is 2023/pb35_zero_length_literal_legal_forms, whose
      *> line 6 (`FUNCTION ORD-MIN(A B)` over two PIC X(2) items) must keep
      *> compiling: the prohibition is on the LITERAL, never on an operand's width.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OMN01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION ORD-MIN("" "AB") TO N.
           DISPLAY "N=" N.
           STOP RUN.
