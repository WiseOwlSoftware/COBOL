## PB6208: bare ALTER. and ENTER. at 2002+ are paragraph headers, not an under-reject

PB6119's probe saw no error for `ALTER.` and `ENTER.` at --std 2023. Re-probe on a fresh build: at --std 85 both draw
COBOL5506 (an operand still due); at 2002, 2014 and 2023 both compile and run. ALTER and ENTER are reserved only at 85
(ReservedWords.Table.cs; absent from §2023:8.9), so at 2002+ the bare word before a period is a paragraph header and a legal
user-defined word (§2023:8.3.2.1 SR1). A program defining and PERFORMing paragraphs ALTER and ENTER prints both DISPLAYs at
2023 and draws COBOL0901 at 85; the real `ALTER P1 TO PROCEED TO P2.` draws COBOL0810 and COBOL1757 at 2023. Nothing to
fix; PB6208 is retired with that evidence. No code, golden or diagnostic code used (COBOL8299-COBOL8301 returned).
