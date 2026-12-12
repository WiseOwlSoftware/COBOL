*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4283-bare-gated-verb-sentence-is-an-incomplete-statement
*> rules: [SR-8.3.2.1-1]
*> portable: unverified
*>---
      *> kb/Work PB4283.  FREE is reserved from COBOL-2002 (ISO 8.9), and the sentence FREE. below is the verb alone.  It is a
      *> paragraph header naming a reserved word only if the program USES the word as a name (8.3.2.1 1), "Reserved words
      *> shall not be used as user-defined words or system-names"; cite.py --check 8.3.2.1 -> OK), and no procedure reference
      *> anywhere writes one.  Nothing written shows a use of the word as a name, while the operand the FREE statement lacks
      *> is a fault the source certainly holds (14.9.15.2 prints "FREE { data-name-1 } ..."; cite.py --check 14.9.15.2
      *> "FREE" -> OK).  So the sentence draws the statement's own refusal, never COBOL0901.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4283BARE.
       PROCEDURE DIVISION.
       MAIN-P.
           FREE.
           STOP RUN.
       OTHER-P.
           EXIT.
*>--- test
*> id: pb4285-next-statement-with-a-stray-word-of-its-own
*> rules: [SR-8.3.2.1-1]
*> portable: unverified
*>---
      *> kb/Work PB4285 item 3.  The MOVE below has no receiving operand (14.9.25.2 prints "TO identifier-2 ..."), and the verb on
      *> the next line begins an ADD statement written with a stray FROM (14.9.2.2 prints no FROM phrase).  ADD is a statement
      *> verb written correctly, so ISO 8.3.2.1 1) ("Reserved words shall not be used as user-defined words or system-names")
      *> is not what the source breaks: the first diagnostic is the ordinary refusal at that token, "unexpected 'ADD'", and the
      *> ADD's own fault, the stray FROM, is reported after it, not lost to a COBOL0901 that consumed the ADD as the receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4285STR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(4).
       01 W-Y PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE W-X TO
           ADD 1 FROM W-Y.
           STOP RUN.
