      *>--- conformance-case
      *> id: suite02-replace-to-end-of-compilation-group-flagged
      *> rules: [2002-GR-7.1.3.3-5, 2002-SR-13.14.2-4]
      *> flag: {kind: syntax, at: [2002], why: "the data-name of the entry is replaced by a literal while the text of the compilation group is read"}
      *> control: suite02-replace-to-end-of-compilation-group-control
      *> source-format: fixed
      *>---
      *> §2002:7.1.3.3 GR5: "A REPLACE statement that is placed in the
      *> active state remains active until it is placed in the inactive
      *> state, it is cancelled, or the end of the compilation group is
      *> reached, whichever occurs first."
      *> §2002:13.14.2 SR4: "If the entry-name clause is specified,
      *> either the data-name format or the filler format may be
      *> specified and the entry-name clause shall immediately follow
      *> the level-number."
      *> The line whose sequence number area reads << is the one
      *> violation at 2002, the data description entry of the second
      *> program of the compilation group, whose name TAG the active
      *> REPLACE statement of the first program turns into a literal;
      *> it is legal at 85, where the same program is the 85 test of
      *> that rule. Its control suite02-replace-to-end-of-compilation-
      *> group-control is the program with REPLACE OFF after the first
      *> program, so the second program keeps its own TAG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3RPA.
       REPLACE ==TAG== BY =="REPLACED"==.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       END PROGRAM TW3RPA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3RPB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  TAG PIC X(6) VALUE "OWN-TG".
       PROCEDURE DIVISION.
       P1.
           GOBACK.
       END PROGRAM TW3RPB.
