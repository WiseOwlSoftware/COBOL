      *>--- conformance-case
      *> id: copy-replacing-non-pseudo-text
      *> rules: [FMT-7.2.3.2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: copy-replacing-non-pseudo-text-control
      *> files: [D3P7CW.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.2: the operands of the REPLACING phrase are ==
      *> pseudo-text-1 == BY == pseudo-text-2 ==, or LEADING or
      *> TRAILING with a partial word in the same delimiters. A word
      *> without them, which the formats up to 2014 have, is no operand
      *> of this one; §2023:E.2 item 1 lists the "Removal of support
      *> for non-pseudo-text operands in the replacing phrase of the
      *> COPY statement". Fails if the older format is kept in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCR01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     COPY D3P7CW REPLACING XX-A BY WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY WS-A
           STOP RUN.
