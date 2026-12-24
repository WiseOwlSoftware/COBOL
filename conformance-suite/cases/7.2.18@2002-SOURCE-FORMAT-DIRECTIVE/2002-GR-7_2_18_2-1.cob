      *>--- conformance-case
      *> id: 2002-GR-7_2_18_2-1
      *> rules: [2002-GR-7.2.18.2-1, 2014-GR-7.3.19.2-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.18.2 GR1: "The SOURCE FORMAT directive indicates
      *> that the source text or library text following the directive
      *> and continuing through a subsequent SOURCE FORMAT directive
      *> shall be treated as fixed form if FIXED is specified, or as
      *> free form if FREE is specified". The program starts in fixed
      *> form. After the directive with FREE its statements begin in
      *> columns 1 to 3, one of them over two lines. After the one with
      *> FIXED columns 1 to 6 hold sequence numbers again.
      *> A compiler that stays in fixed form after the first directive
      *> takes the first letters of the statements as a sequence number
      *> and refuses the program or loses the statements. One that
      *> stays in free form after the second reads 000700 as program
      *> text and refuses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCFMT.
       PROCEDURE DIVISION.
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE"
 "-TAIL"
  DISPLAY "FREE AGAIN"
>>SOURCE FORMAT IS FIXED
000700     DISPLAY "FIXED FORM"
000800     STOP RUN.
