      *>--- conformance-case
      *> id: call_by_content_of_an_unaligned_bit_item
      *> rules: [SR-14.9.4.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR6: "If the BY REFERENCE phrase is specified or
      *> implied for an identifier-2 that is a bit data item,
      *> identifier-2 shall be described such that it is aligned on a
      *> byte boundary". F2 and F3 follow the three bits of F1 without
      *> the ALIGNED clause, so neither is, and both are passed BY
      *> CONTENT, which the rule does not name. The program called gets
      *> the four bits of each and changes its copy; F2 and F3 keep
      *> theirs. The refusal is s14-bit-use-unaligned.
      *> Fails if the rule is applied to BY CONTENT too, or if the bits
      *> are taken from the beginning of the byte.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S3BIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  F1 PIC 1(3) USAGE BIT VALUE B"000".
           05  F2 PIC 1(4) USAGE BIT VALUE B"1010".
           05  F3 PIC 1(4) USAGE BIT VALUE B"0111".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "P7S3BITS" USING BY CONTENT F2
           CALL "P7S3BITS" USING BY CONTENT F3
           IF F1 = B"000" AND F2 = B"1010" AND F3 = B"0111"
               DISPLAY "KEPT"
           ELSE
               DISPLAY "CHANGED"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S3BITS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION USING L.
       SUB-P.
           EVALUATE TRUE
               WHEN L = B"1010" DISPLAY "1010"
               WHEN L = B"0111" DISPLAY "0111"
               WHEN OTHER DISPLAY "OTHER BITS"
           END-EVALUATE
           MOVE B"0000" TO L
           GOBACK.
       END PROGRAM P7S3BITS.
       END PROGRAM P7S3BIT.
