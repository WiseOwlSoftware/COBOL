*>--- conformance-case
*> id: flag_85_function_argument_second
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_function_argument_random_alone
*> source-format: free
*>---
*> §2002:7.2.11.3 GR4e: "If the intrinsic function RANDOM is
*> followed immediately by an arithmetic expression that is
*> enclosed in parentheses, and the function is specified as an
*> argument in an intrinsic function that allows multiple
*> arithmetic expressions as arguments, the function RANDOM shall
*> be flagged." RANDOM is the second argument of MAX. Its value
*> is below one (§2002:15.62.3), so the greatest argument is 2.
*> The marked line is flagged and the program gives its result
*> all the same. Fails if the compiler reports no diagnostic at
*> the marked line that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85FS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R1 PIC 9.
01 R1-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "MAX"
>>FLAG-85 FUNCTION-ARGUMENT ON
    COMPUTE R1 = FUNCTION MAX (2 FUNCTION RANDOM (3)) *> <<
    MOVE R1 TO R1-E
    DISPLAY R1-E
    STOP RUN.
