      *>--- conformance-case
      *> id: 2014-DOC-A_1-58
      *> rules: [2014-DOC-A.1-58]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.6 rule 2e: for an exponent rules 2a to 2d do not
      *> cover, the result is an implementor-defined value that is
      *> normalized and stored in a standard intermediate data item.
      *> docs/conformance, 2014-DOC-A.1-58, gives it; every value below was
      *> computed from that entry with exact decimal arithmetic outside the
      *> compiler, not read from a run.
      *>  P7, P11   exponents 7 and 11, square-and-multiply from the
      *>            low-order binary digit, each product cut to 32 digits:
      *>            4.3712418992685571633943829599793 and
      *>            10.154645093417811653600022138641. From the high-order
      *>            digit the last digits are ...792 and ...642.
      *>  P499999   the same loop: 1.6487192098009269800287132678797. The
      *>            value of exp (499999 * ln B) ends ...2720235.
      *>  P600000   above 500,000 exp (600000 * ln B):
      *>            1.8221182537553152764379267516733, where the loop would
      *>            end ...7461778.
      *> Each line subtracts the leading digits and shifts the rest, so the
      *> low-order digits show.
      *>  The sign of a negative operand-1 past 500,000 follows the parity
      *> of the exponent, 1 and -1 stay exact, a zero operand-1 gives zero,
      *> and a negative operand-1 with a non-integer exponent and 0 ** 0
      *> (rule 4) are size errors.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A158.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(7)V9(6).
       01 E PIC -(7)9.9(6).
       01 Z PIC 9 VALUE 0.
       01 M PIC S9 VALUE -1.
       01 N PIC S9V9(6) VALUE -1.000001.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = (1.23456789012345 ** 7
               - 4.3712418992685571633) * 10000000000000000000000000.
           MOVE R TO E. DISPLAY "P7      " E.
           COMPUTE R = (1.23456789012345 ** 11
               - 10.154645093417811653) * 10000000000000000000000000.
           MOVE R TO E. DISPLAY "P11     " E.
           COMPUTE R = (1.000001 ** 499999
               - 1.6487192098009269800) * 10000000000000000000000000.
           MOVE R TO E. DISPLAY "P499999 " E.
           COMPUTE R = (1.000001 ** 600000
               - 1.8221182537553152764) * 10000000000000000000000000.
           MOVE R TO E. DISPLAY "P600000 " E.
           COMPUTE R = N ** 600001.
           MOVE R TO E. DISPLAY "N ODD   " E.
           COMPUTE R = N ** 600000.
           MOVE R TO E. DISPLAY "N EVEN  " E.
           COMPUTE R = M ** 600001.
           MOVE R TO E. DISPLAY "M ODD   " E.
           COMPUTE R = Z ** 0.5 + Z ** 7 + Z ** 600000.
           MOVE R TO E. DISPLAY "ZERO    " E.
           COMPUTE R = M ** 0.5 ON SIZE ERROR DISPLAY "M .5    SIZE".
           COMPUTE R = Z ** Z ON SIZE ERROR DISPLAY "0 0     SIZE".
           STOP RUN.
