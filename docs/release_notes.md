# Release notes

Platform release notes for the aprendIA bot-building platform, newest first. Pasted from the platform's own Release Notes page (which itself launched 3 August 2026 — there is no earlier changelog to find; platform changes before that date were never documented in this format).

---

## 10 September 2026 — Deleting a contact now cleans up everything, everywhere

Whether a contact is deleted from a conversation or from the Contacts page, all of its data is now cleared consistently, and a new `/deleteme` command lets a contact wipe themselves from any channel.

**New command: `/deleteme`**
Send `/deleteme` from any connected channel (WhatsApp, Facebook Messenger, Instagram, Telegram or Telerivet) to erase the conversation and the contact itself in one step. It does everything `/reset` does — message history, evaluations, moderation notes, human handoff flags — and then removes the contact completely. Like the other commands, it only works when sent as the whole message, and it never reaches the agent or shows up in any channel's command menu. After this, the person can simply write again whenever they want — a brand new, completely blank conversation starts automatically, under the same masked identity as before.

**Deleting a contact from the Contacts page**
The delete button on a contact's page (Chats → Contacts, open a contact and use the trash icon) now clears the conversation first — same cleanup as `/deleteme` — before removing the contact. Deleting a contact from here no longer leaves stray messages or evaluation data behind.

**Fixes**
- Messaging right after a conversation was deleted could quietly fail to save. If a contact's data was deleted (for example using "Reset Team Content" in team settings) and that person then sent a new message, the reply could go through but fail to be saved in the background, without anything visible to the person chatting. Sending a message now always saves correctly, even if the conversation had just been deleted.

---

## 9 September 2026 — Agent Builder (beta) — describe an agent and watch it get built

The agent editor now has an AI assistant that can build and rewire an agent for you. You describe what you want in plain language — "an agent that answers housing questions from our knowledge base" — and it places the nodes, connects them, fills in the prompts and can run a test conversation to show you the result. This is a beta. It edits your canvas directly, and while nothing is written until you press Save, it can and will get things wrong. Treat everything it produces as a draft to review rather than a finished agent.

**Opening it**
Open any agent in Agents → (your agent). In the bottom-right corner of the canvas there's a purple sparkle button — click it to open the Agent Builder panel. Click the chevron to minimise it back to a button, or the X to close it. The panel is only available inside the agent editor, because it works on the agent you have open. It starts closed every time, and its conversation resets when you leave the page.

**Using it**
Type what you want in the box at the bottom and press Enter. As it works, each step appears as a numbered row — "Add Worker", "Connect Workers", "Set Field Value" — with a short summary of what that step did. Click any row to expand it and see exactly what the assistant asked for and what came back, which is the quickest way to understand why something turned out the way it did. A green tick means the step worked; a red icon means it was refused, and the reason is shown on the row. The dropdown above the input picks which AI model does the building. It defaults to a current model and remembers your choice.

Things it can do:
- **Build from a description** — place nodes, wire them together, and set prompts and models.
- **Copy an existing agent** — say "start from the support agent" and it reproduces that agent's whole graph on your canvas, as a template. Your agent keeps its own name and identity, so saving never overwrites the agent you copied from.
- **Change what's there** — add or remove a node, connect or disconnect two nodes, rewrite a prompt, or add fields to an Input, Response or Schema node.
- **Gate a node** — stop a node from running until a condition is met, for example keeping the AI quiet until an onboarding flow has finished asking its questions.
- **Test it** — run a message through the agent and report which nodes ran, what came back, and where it stopped. Ask for several messages in a row and it tests a multi-turn conversation.

**Nothing is saved until you press Save**
Everything the assistant does happens on the canvas in front of you and nowhere else. Review it, then press Save as you would after editing by hand — or navigate away to discard it. One thing to know before testing: an agent that has never been saved has no team attached to it, and anything that reads your content needs one. If a test run says it has no team, save the agent first and run again.

**CMS Navigator — a new node for reading your own content**
There's a new node in the tool section called CMS Navigator 🧪 (also in beta). Connect it to an AI Agent node's tool handle and the agent can look things up in your Smart CMS while it answers. Unlike a plain search, it can move through your content the way you would:
- List what's in an area — the categories in your knowledge base, the sections in a category, the articles in a section. For the service map it can browse by country, region and city, by service category, or by provider.
- Read one article, service or page block in full.
- Search by keyword, either across everything or only inside one branch you've already narrowed down to.

This matters because an agent that can only keyword-search has to guess what your content is called. This one can look first, then read what it finds.

**Setting it up**
The node has three switches — Articles, Service Map and Site Config — one per area of the Smart CMS. All three are on by default; turn one off to keep the agent out of that area. If you turn off all three, the node tells you nothing will be searched. Other fields:
- **Max Results** — how many matches a search returns. Defaults to 5.
- **Preferred Locale** — which language to prefer for translated content. Leave it blank to use your site's default.
- **Report each step** — on by default. Adds a short breakdown to each result saying which parts of the CMS were checked and how many matches each returned, so an empty answer tells you whether it looked in the wrong place or the content genuinely isn't there.
- **Tool Description** — optional. Overrides the description the AI reads when deciding whether to use this node.

**Seeing what it did**
The node shows a Recent calls list of the last calls it made, newest first, each with what it looked for and what came back. Click one to see the individual queries behind it. Entries that refer to a specific article or service have a link that opens that record in the Smart CMS.

**Fixes**
- The service editor no longer crashes when a record disappears. In the Smart CMS service map, if the record you had open was deleted or filtered away, the editor could crash and blank the page instead of closing cleanly.

**Known issues / limits**
- Both features are beta. The Agent Builder can misread what you asked for, and the CMS Navigator's search is keyword-based, so it finds words that actually appear in your content and won't match a synonym.
- Review before saving. The assistant reports what it did, but it can be confidently wrong. Check the canvas and run a test before you save.
- Copying an agent replaces the whole canvas. It should warn you first, but anything unsaved on the canvas is lost when it does.
- Test runs cost money and touch live data. They make real AI calls and read your real CMS content.
- Conversations don't persist. Closing the agent editor clears the Agent Builder chat.
- Save before testing conversation history. An unsaved agent has no permanent conversation identity, so history between test messages works for that session only.
- Site Config blocks have no link. In the CMS Navigator's Recent calls list, articles and services link into the Smart CMS, but page-content blocks don't, because there's nowhere yet to open an individual block.
- Large content is capped. Very large areas are read up to a limit; when that happens the result says so rather than pretending it saw everything.

---

## 1 September 2026 — Only send campaigns to recently active contacts

A campaign can now skip people you haven't heard from in a while. Instead of writing to everyone in the team — including contacts who stopped answering months ago — you set how recent the last message has to be, and only those contacts receive the campaign.

**How to use it**
In Communications → Campaigns, open a campaign and look for "Last heard from (optional)" in the recipients section. Type the number of days you want to allow — for example `40` — and only contacts who sent a message within the last 40 days will be included. Leave the field empty to send to everyone, no matter how long ago they last wrote (the same behaviour campaigns had until now, so existing campaigns are unaffected). The days are counted backwards from the moment the campaign actually runs, not from when you saved it. A daily campaign with a 40-day window therefore re-checks activity on every run, and someone who goes quiet simply stops receiving it.

**What counts as being heard from**
Only messages the person sent you. Replies from the agent don't count — if the bot wrote to someone and they never answered, that contact counts as inactive. Contacts you have never received a message from are always excluded while the filter is on. If you want to reach them, clear the field.

**It applies to both kinds of recipients**
The filter works whether the campaign goes to the whole team or to a list of contacts you picked by hand. This is different from the area code filter, which only applies when sending to the whole team.

**The contact counter**
Right under the field, the number of contacts that pass the filter is shown as you type, so you can see the effect before saving:
- Sending to the whole team: how many contacts in the team wrote within that many days.
- Sending to a hand-picked list: how many of the contacts you selected wrote within that many days, out of the total you picked.

**Your existing contacts are already covered**
The last-message date is recorded from now on as conversations come in, and existing contacts were filled in from their message history when this was released. Nothing is missing and nothing needs to be re-imported — the filter is accurate from the first campaign you create with it.

**Known issues / limits**
- The counter does not take the area code filter into account. When you use both, the number shown may be higher than the contacts that actually receive the campaign — the area code is applied at the moment of sending.
- Commands sent to the agent (like `/reset`) don't update the last-message date, since they aren't part of a conversation.
- The counter is a snapshot from when you typed it. If you leave the campaign form open for a long time, reopen it to see an up-to-date number.

---

## 31 August 2026 — Commands you can type into a conversation

Three short words you can send from any connected channel to act on your own conversation without leaving the chat: start over from scratch, or reveal and hide the real identity behind a contact. They're meant for testing and for support work, and they answer instantly — the agent never sees them.

**How commands work**
Send the command on its own as a complete message, from WhatsApp, Facebook Messenger, Instagram, Telegram or Telerivet. If the whole message matches a command, it runs and you get a short confirmation back. Capital letters don't matter, and spaces before or after are ignored. A command never reaches the agent: there's no typing indicator, the message isn't saved to the conversation and no evaluations run on it. Anything that isn't an exact command — including a message that merely starts with one of these words — is passed to the agent as usual. Each command only affects the conversation it was sent from.

**Starting the conversation over**
Send `/reset` to wipe the conversation and begin from zero. It also responds to its Arabic equivalent, `/إعادة تشغيل`. This clears everything tied to that contact: the message history, the agent's memory of where the conversation was, the saved conversation as it appears in the panels, and all the review information — the evaluation and its severity, the conversation summary, the human handoff flags, the collected data, the internal comments, the moderation notes and the "no reply needed" mark. If the channel groups incoming messages and something was still waiting to be grouped, it's dropped too, so nothing from before the reset arrives afterwards. **Reset was already available, but it used to leave some of that review information behind. Now the contact is genuinely back to how it looked before the first message.**

**Revealing and hiding who's behind a contact**
Contacts are shown under an invented name, so nobody browsing the panels sees who wrote. The real identity is kept aside, encrypted.
- `/deanonymizeme` replaces the invented name with the real one, so the contact shows up under it everywhere in the panels. If the messaging app didn't give a name, the phone number is used instead.
- `/anonymizeme` puts an invented name back.

The change is immediate and shows up in the conversation lists and in moderation without reloading anything. The profile picture is never touched by either command. Those pictures are always generated ones — the real picture is never collected, so there's nothing to reveal or hide there.

**Known issues / limits**
- They work in production, for anyone who knows them. There's no password or permission check: whoever is chatting can send them and act on their own conversation. That's why the identity ones are deliberately long and unobvious.
- The exact word is required. `/reset now` or `/de-anonymizeme` won't run anything; they'll be treated as ordinary messages and answered by the agent.
- Reset can't be undone. The messages and review information are deleted, not archived — the conversation disappears from the panels' history.
- Re-anonymizing doesn't restore the previous invented name. It generates a fresh one, so a contact that goes back and forth will show up under a different invented name each time.
- Revealing the identity needs it to have been stored. If the stored identity is missing or unreadable, you'll get an "invalid encrypted data" reply instead, and nothing changes.
- They never appear in a channel's command menu. Telegram and the rest won't suggest or autocomplete them; you have to know the word and type it.

---

## 21 August 2026 — One webhook address for WhatsApp, Messenger and Instagram

Until now every channel had its own webhook address, so each Facebook Page, Instagram account and WhatsApp number had to be pointed at a different URL. The new Router section replaces that with a single address shared by all of them: you paste it into your Meta app once, and then decide inside the app which incoming account goes to which channel.

**How it works**
Messages from WhatsApp, Facebook Messenger and Instagram all arrive at the same address. What tells them apart is the account that received the message — your Page, your Instagram account or your WhatsApp number. Each of those is registered once in the Router and tied to a channel, and that channel's agent is the one that answers. There is one route per account, not per platform. If you have a Facebook Page, an Instagram account and a WhatsApp number, that's the same three channels you already needed, plus three routes — and one address in your Meta app instead of three. With five Facebook Pages you'd have five routes, all pointing at Messenger channels. Nothing about your existing channels changes. The per-channel addresses keep working exactly as before, so you can adopt the Router gradually, or only for new connections.

**Registering a route**
Go to Communications → Router and click New Router. There are three fields:
- **Title** — a name for you to recognise the route in the list. It has no effect on behaviour.
- **Channel** — which channel answers. The list shows every WhatsApp, Messenger and Instagram channel of your team, with its platform in brackets so you can tell them apart. The channel is what sets the platform, and it's also where the agent, the access token, message grouping, debug and evaluations live.
- **Asset ID** — the numeric ID of the account that receives the messages. This is the value the Router matches against, and where to find it depends on the channel you picked. Once you choose the channel, a note under the field reminds you which ID to paste.

You don't pick the platform: the channel already knows whether it's WhatsApp, Messenger or Instagram, so choose the channel first and the rest follows from it. Once saved, messages arriving for that account are handed to that channel's agent.

**Where to find each Asset ID**
- **Facebook Messenger** — the numeric ID of your Facebook Page, in the Page's settings under "About" or "Page transparency". Same value as the channel's Page ID field.
- **Instagram** — the numeric ID of your Instagram professional account. If your Instagram account is linked to a Facebook Page and the messages come in through that Page, register the Page's ID instead.
- **WhatsApp** — the Phone Number ID, not the phone number itself. Found in your Meta app on developers.facebook.com, under WhatsApp → API Setup, next to the number you're using. Same value as the channel's Whatsapp Phone ID field.

Each account can only be registered once across the whole system, so if someone already registered that ID the row won't save.

**Copying the webhook address**
The address to give Meta is on the Communications → Router page itself, in the two buttons at the top right: QA Webhook and Prod Webhook. Unlike the channels list, there is no separate address per row — every route shares the same one, so you copy it once. Paste it into your Meta app's webhook configuration on developers.facebook.com and subscribe it to messages, the same way you did per channel before. You only do this once per Meta app, no matter how many Pages, Instagram accounts or WhatsApp numbers you later add to the Router. The old buttons on the channels list — Copy Webhook for QA and Copy Webhook for Prod — are still there and still work, for channels you'd rather keep pointing at their own address.

**What still lives on the channel**
The Router only decides who answers. Everything about how it answers stays on the channel in Communications → Channels: the agent, the access token, message grouping, debug and evaluations. Access tokens in particular are never taken from the incoming message, so the channel still needs its Page Access Token or Whatsapp Token filled in. The IDs are the exception. Page ID and Whatsapp Phone ID are now optional on the channel: when a route points at it, the incoming message already carries them and the channel picks them up automatically. Both fields now say so underneath. Instagram channels are the one case that still needs Page ID filled in by hand, because replies are sent through the linked Facebook Page and that ID doesn't travel with the message.

**Known issues / limits**
- Only WhatsApp, Messenger and Instagram. Telegram and Telerivet channels are not routed this way and keep using their own per-channel webhook address.
- One account, one channel. An account can be registered only once, so it can't be split between two agents. If you need different behaviour for different conversations, that has to happen inside the agent.
- Messages for unregistered accounts are ignored. If an account sends messages to the shared address but has no route, nothing happens and the sender gets no reply. If a newly connected Page or number stays silent, check that its Asset ID is registered and that it's pointing at the right channel.
- One channel per platform. A Facebook Page and its linked Instagram account need a channel each, because the two have different message limits and different capabilities. They can still share the same agent, which is what you set on each channel.

---

## 20 August 2026 — Skip onboarding for people who already talked to a human

The Onboard node can now step aside once a conversation has been handed to a human agent, so nobody gets sent back to the beginning of a questionnaire after a real person has already helped them.

**How it works**
When a conversation goes to Human in the Loop, the contact stays marked as having been attended by a human. If the Onboard node has "Disable on HITL" turned on, from that point forward the node stops asking its questions for that contact: whatever the person writes is passed straight through to the rest of the flow, exactly as it arrived. Nothing is rewritten, matched against options or held back — the message continues on to whichever node is connected after the onboarding, as if the onboarding weren't there. For everyone else, the node behaves exactly as before: it asks its items in order, validates the options and builds its summary.

**Turning it on**
Open the agent in the designer and look at the top of the Onboard node — Disable on HITL is the first setting, above Invalid Option Answer and the list of items. It is a single switch, off by default, so existing agents keep working the way they do today. There's nothing else to configure: the human handoff is already tracked per contact, so the switch is all you need.

**Known issues / limits**
- Once a contact has been attended by a human, the onboarding stays disabled for that contact from then on — it doesn't come back after the conversation returns to the agent.
- While the node is stepping aside it doesn't produce its onboarding summary or mark the onboarding as finished, so anything downstream that depends on those won't receive them for that contact.
- The switch applies to the whole node. If you want onboarding skipped only in certain cases, use the node's condition instead.

> **Relevant to onboarding_schema**: this is the platform's own "Onboard" node — the onboarding questions, validation, and its own auto-generated summary are a built-in feature, not custom aprendIA code. The profile-synthesis fabrication bug found in batch 1 may be a defect in this platform feature rather than something specific to aprendIA's configuration. Several `consent_gate_bypassed`/`bypassed_via_adhoc_qa` cases found in batches 1-2 may be explained by Disable on HITL silently kicking in after an undetected human handoff.

---

## 18 August 2026 — Export any list to CSV, Excel or Markdown

Every list in the app can now be downloaded. Pick the format, choose which columns to include and in what order, and decide whether you want the rows on screen or the whole list.

**The list menu**
The toolbar button that used to open the column picker is now a general menu for the list, marked with a gear icon in the top right of the table. It holds two things:
- **Columns** — the same column picker as before, with its search box and its Reset, now as a submenu.
- **Export...** — opens the export window.

**Choosing what to export**
The export window has three parts.

*Format* — pick one:
- **CSV** — opens in Excel, Google Sheets or any spreadsheet. Accented characters display correctly.
- **Excel** — a real `.xlsx` file, where dates and numbers arrive as dates and numbers rather than text.
- **Markdown** — a single table you can paste straight into a document, a ticket or a chat.

*Rows* — how much to take:
- **Current page** — just what you're looking at.
- **All pages** — the entire list, not only the page on screen. A "Max rows" box appears so you can cap how much is downloaded; it starts at 5000. If the list has more rows than that, the window warns you that the file will be cut off, and you can raise the number before exporting.
- **Selected rows** — only the rows you've ticked. Available once you tick at least one.

*Columns* — the list of every column, including the ones you've hidden in the table, so you can include a column in the file without having to show it on screen first. Untick whatever you don't need, and drag the rows by the handle on the left to set the order — the file follows exactly the order you leave here. Select all and Clear all are there for the extremes.

**What ends up in the file**
The values are the ones behind the table, formatted so they stay readable: dates come out as day and time, numbers keep their digits, and anything more complex is written out in full. The header row uses the column titles you see in the table, not internal names. Exporting All pages respects what you're currently looking at — if you've typed something in the search box or sorted by a column, the file contains those same rows in that same order. The file is named after the list it came from.

**Fixes**
- On lists with more than one page, sorting by a column only reordered the rows on the page you were on, instead of re-sorting the whole list. Clicking a column header now sorts the entire list and brings you the correct rows.

**Known issues / limits**
- Selected rows only covers the page you're on. Ticking rows, moving to another page and ticking more will export only the ones on the page you're standing on when you export.
- All pages downloads in batches, so on a long list the export can take a few seconds before the file appears. The default ceiling is 5000 rows.
- In Markdown, a value containing a line break is written with the break marked inline, so the table doesn't split apart when pasted.

---

## 17 August 2026 — Split answers into several messages

An agent can now break a long answer into several separate messages on every channel, so a reply arrives the way a person would type it — a few short bubbles instead of one wall of text.

**How it works**
Write `<break>` in the agent's answer wherever you want a new message to start. Everything before it is sent as one message, everything after it as the next. You can use it as many times as you need.

> Example: `Hi! I can help you with that.<break>First, could you tell me which city you're in?` arrives as two separate messages.

Empty gaps are ignored, so an extra `<break>` at the end or two in a row won't produce a blank message.

**Where it works**
Everywhere the agent answers: WhatsApp, Telerivet, Facebook Messenger, Instagram and Telegram. Until now only Telerivet honoured it — on the other channels the `<break>` text showed up literally in the middle of the reply.

**Files, audio and suggested options**
When an answer carries more than text, the pieces are distributed so the conversation still reads naturally:
- Images, documents and spoken answers go with the first message, so the person sees them right away.
- Suggested options go with the last message, so the buttons are the last thing on screen and don't get buried under the text that follows.

If an answer has no `<break>` in it, nothing changes — it's sent exactly as before.

**In the conversation history**
The full answer is stored as a single entry, with the split points preserved. Conversations in Moderation show it as the separate messages the person actually received, and evaluations still read the answer as one piece rather than judging fragments.

**Fixes**
- On WhatsApp, Facebook Messenger, Instagram and Telegram, an agent using `<break>` had the tag delivered as visible text in the middle of its reply. It now splits the message as intended.

**Known issues / limits**
- Messages are sent one after another with no pause between them. On a busy conversation they may arrive very close together.
- Suggested options and attachments are always placed on the last and first message respectively — there's no way to choose a different one.

---

## 6 August 2026 — Instagram channel

Your agent can now answer the direct messages people send to your Instagram account, alongside the WhatsApp, Telerivet and Facebook Messenger channels.

**Setting it up**
Instagram conversations are answered through the Facebook Page your Instagram professional account is linked to, so the credentials are the Page's — the same ones a Messenger channel uses. Make sure the Instagram account is a professional (Business or Creator) account and is connected to your Page before starting. Go to Settings → Channels, create a new channel and pick Instagram as the type. Then fill in:
- **Agent** — which agent answers the direct messages arriving on this channel.
- **Page ID** — the numeric ID of the Facebook Page linked to your Instagram account, found in the Page's settings under "About" or "Page transparency".
- **Page Access Token** — the token that lets the agent reply. Generated in your Facebook app on developers.facebook.com, selecting your Page and generating a token for it.

Once saved, use Copy Webhook on the channels list and paste that address into your Facebook app's Instagram webhook configuration, subscribing it to messages. Message grouping, Debug and Evaluations behave exactly as on the other channels, so the same agent can serve Instagram and Messenger at the same time without any extra setup.

**What the agent understands**
People can write text, tap one of the suggested options, or send a photo, a video or a voice note. Voice notes are transcribed before the agent reads them. Story mentions, shared posts and stickers are ignored, so the agent won't reply with something out of context when someone tags the account in a story.

**What the agent can send back**
Text, images, video, spoken audio and tappable option buttons. People see the "typing" indicator while the answer is being prepared, and the replies come from your Instagram account's own name and picture.

**Known issues / limits** — Instagram is stricter than Messenger and WhatsApp, and the channel adapts automatically rather than failing:
- Documents can't be sent as attachments. Instagram doesn't allow PDFs or office files in direct messages, so when the agent produces one its link is added to the end of the message and the person opens it in the browser.
- Up to 13 options per message, each at most 20 characters. Extra options are left out, and so are options that are too long.
- Long answers arrive as several messages. Instagram caps a message at 1000 characters — half of Messenger's limit — so longer answers are split at word boundaries, and when the answer also carries options they appear on the last message.
- Images travel without a caption, so a picture and its accompanying text arrive as two separate messages.
- 24-hour reply window. Instagram only allows replying within 24 hours of the person's last message. After that, the reply won't be delivered.

---

## 6 August 2026 — Facebook Messenger channel

You can now connect an agent to a Facebook Page and let it answer people who write to it on Messenger, the same way you already do with WhatsApp and Telerivet.

**Setting it up**
Go to Settings → Channels, create a new channel and pick Facebook Messenger as the type. Then fill in:
- **Agent** — which agent answers the conversations that arrive on this channel.
- **Page ID** — the numeric ID of your Facebook Page. Found in your Page's settings, under the "About" or "Page transparency" section.
- **Page Access Token** — the token that lets the agent reply on behalf of the Page. Generated in your Facebook app on developers.facebook.com, under Messenger settings, by selecting your Page and generating a token for it.

Once saved, use Copy Webhook on the channels list and paste that address into your Facebook app's Messenger webhook configuration, subscribing it to messages. From that point on, anyone writing to your Page is talking to the agent. Message grouping, Debug and Evaluations work exactly as they do on the other channels, so an agent can be moved between channels without reconfiguring it.

**What the agent understands**
People can send plain text, tap a suggested option, press a button, or attach a photo, a document, a video or a voice note. Voice notes are transcribed before the agent reads them, so someone can just talk instead of typing.

**What the agent can send back**
Text, images, documents, videos, spoken audio and tappable option buttons. The agent's name and profile picture come from the Facebook Page itself, and people see the "typing" indicator while it prepares an answer.

**Known issues / limits** — Messenger is more restrictive than WhatsApp in a few ways, and the channel adapts automatically instead of failing:
- Up to 13 options per message, each at most 20 characters. If the agent offers more, only the first 13 are shown; options that are too long are left out.
- Long answers arrive as several messages. Messenger caps a message at 2000 characters, so longer answers are split at word boundaries. When the answer also carries options, they appear on the last message.
- Images travel without a caption. Messenger has no caption field, so a picture and its accompanying text arrive as two separate messages.
- 24-hour reply window. Facebook only allows replying within 24 hours of the person's last message. After that, the reply won't be delivered.

---

## 6 August 2026 — Telegram channel

Your agent can now answer on Telegram, joining WhatsApp, Telerivet, Facebook Messenger and Instagram.

**Setting it up**
Telegram is the quickest channel to connect: it needs a bot and nothing else — no business account, no linked page, no app review.
1. In Telegram, open a chat with @BotFather, send `/newbot` and follow the prompts to name your bot. BotFather replies with a bot token, a long string that looks like `123456:ABC-DEF...`.
2. Go to Settings → Channels, create a new channel and pick Telegram as the type.
3. Fill in the Agent that will answer, and paste the token into Bot Token.
4. Use Copy Webhook on the channels list and register that address with your bot so Telegram knows where to deliver messages.

Message grouping, Debug and Evaluations work exactly as on the other channels.

**What the agent understands**
People can write text, tap one of the suggested options, or send a photo, a document, a video or a voice note. Voice notes are transcribed before the agent reads them, and text sent along with a photo is read as part of the message. Files someone sends are re-published to secure storage before the agent sees them, so nothing tied to your bot's credentials is ever passed along.

**What the agent can send back**
Text, photos, documents, videos, audio and tappable options. Telegram is the most generous of the channels here:
- Options appear as a keyboard under the message, and tapping one sends it as a normal reply. There's no limit of 3 or 13 options like on the other channels, and long labels aren't cut.
- A photo with its text arrives as a single message, with the text as the picture's caption.
- Spoken answers arrive as real voice notes, playable inline instead of as an audio file attachment.
- Answers can be far longer — Telegram allows about 4000 characters per message, twice WhatsApp's room and four times Instagram's, so replies are split much less often.
- No reply window. Unlike Messenger, Instagram and WhatsApp, Telegram lets the agent answer at any time, with no 24-hour limit.

**Known issues / limits**
- One-to-one chats only. If the bot is added to a group, it stays silent instead of replying to every message in the conversation.
- Edited messages are ignored. Editing a message already sent won't make the agent answer again.
- Stickers, locations and shared contacts are ignored, so the agent won't reply out of context to them.

---

## 3 August 2026 — Release Notes

There's now a Release Notes page where you can catch up on the latest changes to the app, all in one place.

**Where to find it**
Open Settings in the side menu and choose Release Notes. You'll see the updates listed one after another, newest at the top, so you can simply scroll down to read through older ones.

**What each entry shows**
Every entry shows the date it was published, followed by a short write-up explaining what changed and how to use it. There's nothing to set up or configure — just open the page whenever you want to see the most recent improvements.

---

## 3 August 2026 — Reset a team's content

You can now wipe all of a team's activity in one action, without deleting the team itself. This is useful when you want to start fresh — for example after testing — while keeping the team, its agents, and its settings in place.

**Danger zone**
At the bottom of a team's settings page there's a new Danger zone with a Reset Content button. Pressing it opens a confirmation window that explains exactly what will be removed: all chats, contacts, events, and conversation states belonging to the team. To avoid accidents, you must type the team's name to unlock the button — the same safeguard used by tools like GitHub. If the name doesn't match, the action stays disabled. While the reset runs, the button shows a spinner and the window stays open so it can't be dismissed midway. When it finishes, you get a confirmation that everything was deleted.

**Known issues / limits**
- This action cannot be undone — once the content is removed there is no way to recover it.
- The team, its agents, and its configuration are kept; only the conversation content is cleared.

---

## 13 July 2026 — Channels

**✨ New: Channels**
You can now connect an agent to a messaging service through a Channel — a single place to set up and manage each connection. Supported types: WhatsApp, Telerivet, and the in-app chat. Each channel keeps its own settings: which agent answers, its credentials, debug mode, and how incoming messages are grouped. One entry point handles every channel, making setup simpler and more consistent.

**💬 Smarter handling of rapid messages**
Channels can now decide what to do when someone sends several messages in a row:
- **None** — each message is answered right away.
- **Debounce** — waits a few seconds and, if more messages keep arriving, groups them into a single one before the agent replies. Ideal for users who type in short bursts.
- **Single instance** — answers the first message immediately and, while the agent is still working, holds any new messages and processes them together once it finishes. Prevents overlapping replies to the same person.

(Message grouping applies to WhatsApp and Telerivet. The in-app chat always replies immediately.)

**⚡ Faster replies**
The agent now sends its answer first and runs the conversation evaluation afterwards, so users get a response without waiting on background analysis.

**🐛 Fixes**
- Conversation evaluations now use the most recent messages as context (previously they could rely on older ones), improving accuracy.
