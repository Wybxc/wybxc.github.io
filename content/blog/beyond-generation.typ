
#import "/templates/post.typ": post

#show: post.with(
  title: "The Non-generative Role of Generative AI in Creative Work",
  pubDate: datetime(year: 2026, month: 12, day: 18),
)

= The Non-generative Role of Generative AI in Creative Work

Not long ago, I experimented with using AI to produce a film, providing it with a script, reference materials and detailed creative directions.
The result was _White Christmas Night_#footnote[
  The film is available on #link("https://www.bilibili.com/video/BV1f2CmztEKR")[Bilibili], with Chinese text and Japanese voice acting only.
], a thirty-six-minute visual novel with more than 170 shots, over 400 lines of recorded dialogue and thirty pieces of music.

What surprised me was not so much the finished film as the way the AI went about making it.
Rather than relying on the tools a human filmmaker would typically use, it wrote its own software to perform much of the same work.
It derived characters' lip movements from their voices, approximated their geometry to calculate how light would fall upon them, and generated visual and sound effects from common descriptions of events.

Much of the debate about generative AI in art concerns whether AI is capable of genuine creativity.
Can it produce something original, or does it merely reproduce patterns found in its training data?
These questions arise largely from considering AI as a producer of creative content.

The making of this film suggested another possibility.
I shall call it the _non-generative participation_ of generative AI in creative work: the use of AI to develop the means of creation rather than directly produce the content of a work.
The distinction concerns the role AI plays in the creative process, not whether it generates anything in a technical sense.
In this role, its contribution to creative work need not depend on its own capacity for creativity.

== The Economics of Toolmaking

There is nothing particularly new about writing software to make a film.
A human filmmaker could, in principle, develop the very same tools.
But why do human filmmakers generally rely on existing tools, whereas the AI chose to build its own?

Developing a tool is itself a considerable undertaking.
For a filmmaker who needs a particular visual effect, it is usually more economical to work with an existing application than to write a new one.
The development of creative tools has therefore largely been a separate activity from the making of individual works.
A tool is typically designed to serve many creators across many projects, so that the cost of developing it can be spread across its uses.

Generative AI is changing this economic balance.
A program that would once have taken hours to write may now take minutes.
A tool can become worth making for one film, one scene, or even a single effect.

This suggests a different way of employing generative AI in creative work.
Rather than asking AI to produce a particular artistic effect, a creator can ask it to develop the means of producing that effect.
The former provides the creator with a result; the latter can provide a way of producing, varying and combining such results throughout the making of a work.
Toolmaking can thus become an ordinary part of the creative process rather than a separate undertaking.

This may explain why AI wrote so much of its own software in making _White Christmas Night_.
But the significance of inexpensive toolmaking goes beyond saving time and effort.
It allows creators to reconsider the very means through which they express their ideas.

== The Freedom to Express

Creative work does not consist in specifying every detail of a finished work.
It also involves deciding which details are worth specifying and which can be derived from other creative decisions.

Creative tools embody a particular division between the two.
A keyframe editor derives hundreds of intermediate states from a few selected ones; a particle system produces a snowfall without requiring anyone to specify the position of every snowflake.
In each case, the tool determines which information the creator needs to provide and how the remaining details are derived.

When this division does not correspond to what the creator wants to express, the tool imposes what might be called an _expressiveness tax_: the additional effort required to translate a creative intention into the terms of the tool's representation.

Consider a filmmaker who wants the music to fade before every line of dialogue and recover gradually afterwards.
Drawing a volume curve for an individual line of dialogue is easy enough.
Expressing the same intention as a rule that applies to _every_ line is considerably harder.
The filmmaker wants to specify a relationship between music and dialogue, but the tool may require them to specify each of its consequences individually.

Even when an application provides automatic music ducking, it embodies assumptions about how that relationship ought to work.
A filmmaker might want the music to respond differently to questions and statements, or to remain quiet until another character begins to speak.
Such intentions may be perfectly reasonable within a particular film, yet too specific to justify dedicated features in a general-purpose audio editor.

A general-purpose creative tool must choose its abstractions before the particular needs of a work are known.
Its abstractions are therefore designed primarily around needs common to many works.
Even a highly expressive tool cannot make every possible creative intention equally easy to express.

This matters because the cost of expressing an idea can influence whether that idea survives the creative process.
When an intention is difficult to realise with the tools at hand, a creator may simplify it, substitute something easier to produce, or abandon it altogether.
The finished work may consequently reflect not only the creator's intentions but also the assumptions embodied in their tools.

The ability to develop tools for a particular work allows creators to reconsider those assumptions.
Rather than working within the abstractions provided by an existing audio editor, the filmmaker can have AI develop a tool in which the desired relationship between music and dialogue can be expressed directly.
The creator can specify the relationship itself rather than repeatedly specifying its consequences.

In _White Christmas Night_, lip movements, subtitles and changes in music volume could all be derived from the temporal structure of dialogue.
Information that would otherwise have to be maintained independently could instead be expressed as a set of relationships within the film.

A creative tool is, in this sense, a language for expressing creative intentions.
The freedom afforded by AI-assisted toolmaking lies not merely in reducing the cost of expression, but in allowing creators to shape that language.
Instead of adapting an idea to the representation offered by a tool, the creator can develop that representation alongside the work itself.

== The Freedom to Explore

So far, I have been treating creative work as the realisation of an intention.
But much of creative work consists in discovering what that intention is.

Donald Schön described design as a reflective conversation with the materials of a design situation.#cite(<schonDesigningReflectiveConversation1992>)
In working with materials, creators discover possibilities that they could not have anticipated before beginning the work.
A keyframe adjusted by hand may suggest a new way of moving a camera.
Moving a sound along a timeline may reveal a relationship between picture and sound that had not occurred to the filmmaker.

The tools through which creators engage with their materials therefore play a role in the formation of creative intentions.
A tool determines not only how an idea can be expressed, but also which aspects of a work can readily be varied, compared and experimented with.

Consider again the relationship between music and dialogue.
Once this relationship is expressed as a rule, the filmmaker can experiment with the musical rhythm of an entire conversation rather than adjust the volume of each individual line.
A different way of representing the same material gives rise to a different way of exploring it.

Inexpensive toolmaking allows creators to develop such ways of exploring their materials as part of the creative process itself.

One example from the making of _White Christmas Night_ was the lighting of Live2D characters.
Having the characters respond to the lighting of their surroundings was not part of my original creative directions.
It was an idea I began to consider once I realised that AI could develop software specifically for the needs of the film.
Rather than adjusting the appearance of each character manually for different backgrounds, I could have AI develop a tool that approximated their geometry and illuminated them according to their surroundings.

Such a tool offers a different way of thinking about the appearance of a character.
Instead of experimenting with the brightness and colour of the character in isolation, I could experiment with the lighting of the scene as a whole and observe how the character responded to it.
The relationship between the character and the environment could itself become a subject of creative exploration.

What matters here is that the possibility of developing such a tool influenced my creative thinking.
An artistic possibility that I had not initially considered became worth exploring because I could readily develop the means of exploring it.

The value of AI-assisted toolmaking thus lies not only in making existing intentions easier to realise.
By allowing creators to develop new ways of engaging with their materials, it can also help them discover intentions that they might otherwise never have formed.

== Beyond Generation

As AI reduces the cost of developing software, creators can increasingly afford to develop tools around the needs of their work, rather than adapt their work to the capabilities of existing tools.
The means of expression themselves can become part of the creative process.
This can expand both what creators are able to express and what they come to imagine.

This brings us back to the question of whether AI is capable of genuine creativity.
Even if we grant that AI possesses no genuine creativity of its own, it does not follow that its participation in creative work cannot foster human creativity.
Its creative value can lie in the opportunities it affords creators to express and explore their own ideas.

What I look forward to is not so much the art that increasingly capable AI might create, as the new ways of making art that it might make available to us.

#bibliography("references.bib")
