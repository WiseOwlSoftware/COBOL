      *>--- conformance-case
      *> id: nonnumeric-literal-of-160-with-doubled-quotation-marks-85
      *> rules: [1985-SR-IV.4.2.2.2.1-p1, 1985-SR-IV.7.2.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.2.1 p1: "The implementor must allow for
      *> nonnumeric literals of 1 through 160 characters in length. The
      *> length of a nonnumeric literal applies to its representation
      *> in the object program."
      *> The literal begins and ends with a doubled quotation mark,
      *> which stands for one (SR2). It holds 160 characters in the
      *> object program and 162 between its delimiters in the source,
      *> so a compiler that counts the source characters against the
      *> limit of 160 refuses it.
      *> The four lines show the 160 characters, 40 in each: the first
      *> and the last character are the quotation marks.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L160.
           05  PART-1 PIC X(40).
           05  PART-2 PIC X(40).
           05  PART-3 PIC X(40).
           05  PART-4 PIC X(40).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE """ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQ
      -    "RSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDE
      -    "FGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMN""" TO L160.
           DISPLAY PART-1.
           DISPLAY PART-2.
           DISPLAY PART-3.
           DISPLAY PART-4.
           STOP RUN.
