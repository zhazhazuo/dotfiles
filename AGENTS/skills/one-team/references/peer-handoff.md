# The card, the receipt and the reply

The `team` tool builds the card and delivers it over pi-intercom. This file states what the
builder receives and what the results mean.

## The card

One `send` call delivers one card with one task. The card carries this session's id and name as
the answer address, forbids an ask, and names `~/.agents/skills/intercom-coordination/SKILL.md` as
the protocol the builder reads before its first message.

## The receipt

The send result carries the delivery status, the message code and the message id. A failed
delivery returns an error that states nothing was sent twice. When the status is `unknown`, the
message may have arrived: capture the pane before you send a new card.

## The reply

The builder's answer arrives as a message in this session, and it needs no answer. When no message
arrives, the send result names `action=capture`.

## Limits

- An ask from the builder needs an answer through the intercom tool, when that tool is declared.
- A send refuses a builder that is not on the intercom roster, and names `action=capture`.
