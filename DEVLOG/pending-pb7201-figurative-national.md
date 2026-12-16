## HIGH-VALUE and LOW-VALUE into a DYNAMIC LENGTH national item take the national collating sequence

kb/Work PB7201. Under a PROGRAM COLLATING SEQUENCE, `MOVE LOW-VALUE TO D` for `01 D PIC N DYNAMIC LENGTH` stored the alphanumeric
sequence's lowest character where §2023:8.3.3.6.4 GR1 and GR7 require the national one; `INITIALIZE ... REPLACING NATIONAL DATA BY
LOW-VALUE` and a dynamic-length item under an OCCURS entry did the same. The probe showed the ANY LENGTH national formal (2014, 2023) and
every fixed-width receiver were already right, and SPACE, ZERO, QUOTE and ALL literal unaffected. Two arms built the dynamic-length fill
without the receiver's character context: `AlphanumericMove.TryBuildRunTimeWidth` passed `PicCategory.Alphanumeric`, and
`ElementaryMoveConverter.SendingCharacters` called `OperandText.AsString` with no category. `MoveClassifier.CharacterContext` is now the one
reader of a receiver's figurative context; the tree arm fills from the receiver, and `SendingCharacters` takes the receiver (item or slice)
and passes its context. Witnesses: `pb7201_figurative_national_dynamic_length` (2014 and 2023; the unfixed build prints `MD=[B]`) and
`pb7201_figurative_national_any_length` (2014 and 2023). The probe also found FUNCTION LENGTH of a dynamic-length national item returning its
byte count, filed as kb/Work PB7240.
