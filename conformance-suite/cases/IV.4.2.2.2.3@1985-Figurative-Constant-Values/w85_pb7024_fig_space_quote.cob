      *>--- conformance-case
      *> id: w85_pb7024_fig_space_quote
      *> rules: [1985-GR-IV.4.2.2.2.3-2, 1985-GR-IV.4.2.2.2.3-5]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024. §1985:IV.4.2.2.2.3: "[ALL] SPACE, [ALL] SPACES
      *> Represents one or more of the character space from the
      *> computer's character set"; "[ALL] QUOTE, [ALL] QUOTES
      *> Represents one or more of the character ' " '". Shown only by
      *> equality with literals and alphanumeric DISPLAY, never by an
      *> ordinal position.
      *> SP=[   ] and SP1=[ ]: SPACE fills X(3); DISPLAY SPACE is one.
      *> SPEQ=Y: X3 equals a literal of three spaces.
      *> QT=["""], QT1=["]: QUOTES fills X(3); DISPLAY QUOTE is one.
      *> QTEQ=Y: a doubled quotation mark in a nonnumeric literal is one
      *> quotation mark, so """""""" holds three, equal to X3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85FSQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO X3.
           DISPLAY "SP=[" X3 "]".
           DISPLAY "SP1=[" SPACE "]".
           IF X3 = "   " DISPLAY "SPEQ=Y" ELSE DISPLAY "SPEQ=N".
           MOVE ALL QUOTES TO X3.
           DISPLAY "QT=[" X3 "]".
           DISPLAY "QT1=[" QUOTE "]".
           IF X3 = """""""" DISPLAY "QTEQ=Y" ELSE DISPLAY "QTEQ=N".
           STOP RUN.
