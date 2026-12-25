- **D-DL2 — the SIZE of a dynamic-length RECEIVING operand is its maximum size**.
  §2023:8.5.1.10.4 fixes a dynamic-length item's size only where it is a SENDING operand or reference-modified —
  *"treated as a fixed-length data item whose length is the dynamic-length elementary item's current length"* — and
  for a receiving operand gives the new CONTENT (*"the new value becomes the content of the item"*), not a size.
  Two statements bound what they store or examine by the receiver's size: STRING (§2023:14.9.43.4 GR6/GR8, *"the number of
  character positions in the data item referenced by identifier-3"*) and UNSTRING without DELIMITED BY (§2023:14.9.48.4
  GR11b, *"the size of the current receiving area"*). **WiseOwl COBOL reads
  that size as the item's MAXIMUM size (§2023:8.5.1.10.1)**: an item "for which the number of character positions
  allocated to the data item may vary during program execution" can receive as many as it may hold. For STRING,
  GR7 (*"only the portion of the data item referenced by identifier-3 that was referenced during the execution
  of the STRING statement is changed"*) still governs, so the new length is the old content's, extended through
  the last position written, and a position between the old end and the pointer is a space — the character
  §2023:14.9.39.4 GR39 gives every position a dynamic-length item grows by. **Rejected reading:** the CURRENT length,
  which makes an empty dynamic-length item unwritable by STRING (every character an overflow) and makes UNSTRING
  examine zero characters. Written once for the emitters (`ReceivingStore.DynamicReceivingSize`, beside the one
  elementary character receiving store `ReceivingStore.Characters`) and read by STRING and, through the ONE receiver-size reader
  `ReceivingStore.CharacterPositions`, by UNSTRING's examination size
  (`ReceivingStore.ExaminationSize`); witnessed by `conformance:cases/14.9.43-STRING/pb871_dynamic_length_receivers`
  (STRING into an empty item, into a longer one, through a grown gap and past the maximum; UNSTRING with and
  without DELIMITED BY).
  **ACCEPT format 1 fills no maximum.** §2014:14.9.1.3 GR4a and §2023:14.9.1.4 GR4a request additional data while *"the size of the
  receiving data item … exceeds the size of the transferred data"*, but a dynamic-length receiver has no size of its own to exceed it:
  *"the new value becomes the content of the item. The new length of the dynamic-length elementary item is determined by the length of
  new content"* (§2014:8.5.1.7.3, §2023:8.5.1.10.4; COBOL-2002 has no dynamic-length item). One transfer (A.1 item 5) is therefore the whole
  new content and gives the item its length, whatever its length was before, and is *"truncated on the right"* at the maximum. The last
  sentence of §2014:14.9.1.3 GR4b and §2023:14.9.1.4 GR4b, on a zero-length item, is for zero-length items of the other kinds. At the end
  of the input nothing is transferred, so the new content is empty and the length is zero (§2023:8.5.1.10.4: *"If the length of the
  sending operand is zero, no data is moved and the new length of the dynamic-length elementary item is set to zero"*). **Rejected
  reading:** the maximum as the size to fill, which reads the device to its end for an item without a LIMIT phrase. The transfer is
  `AcceptSource.DeviceTransfer`; witnessed by `conformance:cases/14.9.1-ACCEPT/pb8091_accept_dynamic_length`.
  **SET of a condition-name is no part of this determination.** §2023:14.9.39.4 GR6 and GR7 and §2014:14.9.35.3 GR6 and GR7 ask the LENGTH
  of the conditional variable, not its size, and put no condition before the question: *"If the length of the conditional variable is zero,
  the SET statement leaves it unchanged"*. A dynamic-length item has a current length, *"the number of character positions in the content of
  the data item at any given time"* (§2014:8.5.1.7, §2023:8.5.1.10.1), so one of length zero keeps it and stores no VALUE literal
  (`SetNodes.Conditions`); one with a content takes the literal as its new content (§2014:8.5.1.7.3, §2023:8.5.1.10.4). Witnessed by
  `conformance:cases/14.9.39-SET/set-condition-name-of-an-emptied-dynamic-item`. A MOVE does store into an empty dynamic-length item, because
  §2014:14.9.24.3 GR8 and §2023:14.9.25.4 GR8 send that item to §2014:8.5.1.7.3 and §2023:8.5.1.10.4.
