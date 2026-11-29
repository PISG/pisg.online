# Privacy and Quebec's Law 25

Quebec's *Act respecting the protection of personal information in the private sector* (as changed by Law 25) applies to
anyone who collects personal information about people in Quebec, including a hobby website. A nick, a message and an
`ident@host` can identify a person, so channel logs are personal information.

**This is not legal advice.** It explains how this project handles each duty so you can do the same, truthfully, for yours.
The policy page ([`site/privacy.html`](../site/privacy.html), French and English) is an example: copy the structure, not the
facts.

## The checklist

| Duty | What the law asks | How pisg.online does it | What you must change |
| --- | --- | --- | --- |
| Person in charge | name a person responsible and publish how to reach them | section 1 of the policy: the operator's IRC nick and where to find them | your own name and a contact people can really use; an e-mail address is stronger than a nick |
| Notice at collection | say what is collected, why, and by what means, when it is collected | the policy page, a link at the foot of every page, and the bot's away message: *Channel logged, used only for public stats – <policy>* | the same notice where your users will see it (topic, join message, away message) |
| Purposes | use the information only for the stated purpose | one purpose: public channel statistics. No profiling, ads, sale or automated decisions | keep it true |
| Consent / optional data | clear consent for what is optional | the `!id` profile is optional and deleted with `pisgdel` | say how to withdraw |
| What is published | limit what is shown | no `ident@host`; personal pages `noindex`, 20 lines minimum, only self-declared aliases are named | decide your own limits |
| Third parties | say who else gets the data | nobody; the site loads nothing from a third party (avatars are self-hosted; CSP enforces it) | list any service you use |
| Outside Quebec | say if data leaves the province and assess it | hosted at AWS in Ohio, stated in the policy | name your host and region; write the assessment (below) |
| Retention | keep only as long as needed, say how long | raw logs: no time limit, because the statistics are cumulative; web access logs about 14 days; profiles until deleted | pick a real number. This project's weakest point is the unlimited raw log |
| Rights | access, rectification, portability, withdrawal, de-indexation / cessation of dissemination | policy section 7; removal from the public statistics through `optout.cfg` within 3 hours; answer within 30 days; complaint to the CAI | an address that is read and a person who answers |
| Security | reasonable measures | group-only permissions on logs, SSH keys, HTTPS, CSP, no third-party scripts, a request approval step | review them regularly |
| Incidents | keep a register; notify when there is a risk of serious harm | policy section 8, `docs/OPERATIONS.md` | keep the register for real |
| Minors | consent of the parent under 14 | policy section 9 | adapt |

## The transfer outside Quebec

Storing logs on a server in the United States is a communication of personal information outside Quebec. You must do a
*privacy impact assessment* (*évaluation des facteurs relatifs à la vie privée*) before. A short one is enough for a
small project; it should say:

1. what is sent (channel logs, with hostmasks) and how sensitive it is (low to medium: nicks and public chatter);
2. the purpose (public statistics) and the need to host abroad;
3. the protections: encryption in transit, access limited to the operator, no sale, no sharing;
4. the legal regime of the destination and the risk it carries;
5. the conclusion: accepted, with which conditions.

Keep it dated, next to your policy. It does not have to be public.

## Improving on what this project does

* **Strip `ident@host` from old logs** after about 30 days. Statistics only need the nick, and the hostname is the
  most identifying part of a log line.
* **Set a retention limit** for raw logs, or anonymise them after a period.
* **Publish a contact address** as well as an IRC nick.
* **Join notice**: have the bot say one line when it joins a channel, not only in its away message.
* **`noindex` the channel pages** if you want to make de-indexation easy to honour.

## Adapting the policy page

`site/privacy.html` holds the French text in one `<article>` and the English text in another; a few lines of JavaScript
show the right one and remember the choice. To reuse it:

1. replace every fact (responsible person, host and region, retention, contact);
2. delete sections that do not apply (profiles, personal pages);
3. keep the headings. People who read several policies find things faster when the order is the usual one;
4. date it and keep the previous versions.
