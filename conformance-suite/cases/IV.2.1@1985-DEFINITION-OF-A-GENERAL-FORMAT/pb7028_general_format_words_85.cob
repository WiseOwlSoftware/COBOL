      *>--- conformance-case
      *> id: pb7028_general_format_words_85
      *> rules: [1985-SR-IV.2.1.2-p1, 1985-SR-IV.2.1.2-p2,
      *>    1985-SR-IV.2.1.6-p2, 1985-GR-IV.4.2.2.1.3-L2.1,
      *>    1985-GR-IV.4.2.2.1.3-L2.2, 1985-GR-IV.4.2.2.1.3-L2.3,
      *>    1985-SR-IV.4.2.2.1.3.1-1, 1985-SR-IV.4.2.2.1.3-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: the words of a general format and the
      *> reserved words, in their legal use. §1985:IV.2.1.2 p1
      *> (cite.py: OK): "All underlined uppercase words are called key
      *> words and are required when the functions of which they are a
      *> part are used. Uppercase words which are not underlined are
      *> optional to the user and need not be written in the source
      *> program." §1985:IV.2.1.2 p2 (cite.py: OK): "Lowercase words,
      *> in a general format, are generic terms used to represent
      *> COBOL words, literals, PICTURE character-strings,
      *> comment-entries, or a complete syntactical entry that must be
      *> supplied by the user." §1985:IV.2.1.6 p2 (cite.py: OK): "The
      *> separator period, when used in the formats, has the status of
      *> a required word."
      *> §1985:IV.4.2.2.1.3.2 (cite.py: OK): "Within each format,
      *> uppercase words that are not underlined are called optional
      *> words and may be specified at the user's option with no
      *> effect on the semantics of the format." "There are three
      *> types of reserved words:" required words, optional words and
      *> special purpose words (§1985:IV.4.2.2.1.3, cite.py: OK), a
      *> required word being a key word or a special character word
      *> (the arithmetic operators and the relation characters,
      *> §1985:IV.4.2.2.1.3.1), and a reserved word "must not appear
      *> in the programs as user-defined words or system-names"
      *> (§1985:IV.4.2.2.1.3 p1, cite.py: OK).
      *> The program writes each condition twice, with the optional
      *> words IS, NOT and THAN written out and omitted, the
      *> arithmetic operators + and * as special character words, the
      *> key words PICTURE, VALUE, ADD and GIVING, the optional
      *> words TO (not underlined in ADD format 2, §1985:VI.6.6.2),
      *> PICTURE IS and VALUE IS, and the figurative constants
      *> ZERO, SPACE and ALL (the special purpose words). The
      *> data-names ADD-1 and SIZE-X contain reserved words as parts
      *> only: they are user-defined words, not reserved ones. Each
      *> statement ends with its separator period.
      *> Derivation: NUM-A and NUM-B hold 5, so A to D all show: EQUAL
      *> TO and = test the same relation, IS NOT GREATER THAN and NOT
      *> > test the same relation. ADD NUM-A TO NUM-B GIVING NUM-C is
      *> 10 (E 10). COMPUTE NUM-C = NUM-A + NUM-B * 2 multiplies
      *> first: 5 + 10 = 15 (F 15). MOVE ALL "AB" fills the five
      *> characters with ABABA (G). MOVE SPACE fills two characters,
      *> so H shows the text H, three spaces and I (the two spaces of
      *> SP between the literal's space and the I). The last line
      *> shows ADD1 and SIZX.
      *> How it can fail: a compiler that treats an optional word as
      *> required or as meaningful, refuses a data-name that merely
      *> contains a reserved word, or reads the operators with another
      *> precedence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028GFW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NUM-A PICTURE IS 99 VALUE IS 5.
       01  NUM-B PIC 99 VALUE 5.
       01  NUM-C PIC 99 VALUE ZERO.
       01  ED PIC Z9.
       01  ADD-1 PIC X(4) VALUE "ADD1".
       01  SIZE-X PIC X(4) VALUE "SIZX".
       01  FILL-1 PIC X(5).
       01  SP PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF NUM-A IS EQUAL TO NUM-B DISPLAY "A EQ-LONG".
           IF NUM-A = NUM-B DISPLAY "B EQ-SHORT".
           IF NUM-A IS NOT GREATER THAN NUM-B DISPLAY "C NG-LONG".
           IF NUM-A NOT > NUM-B DISPLAY "D NG-SHORT".
           ADD NUM-A TO NUM-B GIVING NUM-C.
           MOVE NUM-C TO ED.
           DISPLAY "E " ED.
           COMPUTE NUM-C = NUM-A + NUM-B * 2.
           MOVE NUM-C TO ED.
           DISPLAY "F " ED.
           MOVE ALL "AB" TO FILL-1.
           DISPLAY "G " FILL-1.
           MOVE SPACE TO SP.
           DISPLAY "H " SP "I".
           DISPLAY "I " ADD-1 " " SIZE-X.
           STOP RUN.
