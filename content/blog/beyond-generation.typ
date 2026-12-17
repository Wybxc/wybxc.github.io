#import "/templates/post.typ": post
#show: post.with(
  title: "The Non-generative Role of Generative AI in Creative Work",
  pubDate: datetime(year: 2026, month: 12, day: 14),
  draft: true,
)

= The Non-generative Role of Generative AI in Creative Work

Not long ago, I tried having AI make a film on its own. The result was #link("https://www.bilibili.com/video/BV1f2CmztEKR")[_White Christmas Night_], a thirty-six-minute visual novel with more than 170 shots, over 400 lines of recorded dialogue, thirty pieces of music,#footnote[
  The production records list 177 shots, 511 on-screen text events, 412 Japanese voice clips and 30 music cues. The film is a fan-made, offline visual novel using two-dimensional character art.
] and a continuous succession of character performances, camera movements and animated scenery.

What surprised me was how the film was made. To make a character's mouth move as she spoke, the AI analysed the frequencies in her voice and wrote a program to calculate how far her mouth should open. To make a flat, two-dimensional character look as though she belonged in a particular room, it approximated the shape of her face and shoulders and calculated how light would fall on them. And instead of adjusting the music around each line of dialogue, it wrote a program that worked out the volume of the music from the timing of the characters' speech.

The same approach extended to the way the different parts of the film were put together. In a scene where two characters clink their glasses, the flash at the point of contact and the sound of the collision were derived from the same description of the event. There was no need to line up the two effects afterwards. At one point, more than two hundred voice recordings were replaced without moving the beginning of a single shot. Even checking the finished film#footnote[
  The visual check sampled the encoded picture during each text event and measured whether the expected strokes were visible. The voice replacement involved 241 clips.
] became an occasion for writing a program: the AI devised a way to check whether the subtitles appeared properly.

Computer graphics, signal processing and procedural animation all predate modern generative AI by decades. A person could make a film in exactly the same way.

But if people can make films this way, why don't they usually do so?

The answer may have less to do with how quickly the AI works than with the kind of work it chooses to do. In these examples, it was not doing familiar tasks more quickly; it was doing something else instead. Much of its contribution to the film did not consist of generating images or sounds at all.

== Why Do We Need Tools?

A tool does more than make an existing task easier; it changes the tasks that have to be performed. Consider the keyframe, a familiar concept in animation. To animate a ten-second movement at thirty frames per second, an animator need not specify three hundred distinct poses. A few poses at significant moments will do, and the computer can work out what happens in between. This is an extraordinarily useful way of representing movement. But suppose the desired effect is not a succession of particular poses at particular moments, but a continuous, slightly irregular sway. The animator is interested in a property of the movement, whereas the keyframe editor is interested in its states at particular times. Depending on the facilities available, expressing the former in terms of the latter may require a surprising number of decisions.

There is a curious tension here. We invent tools to save ourselves work, yet the use of those tools can itself become a source of work.

Much of this apparent contradiction can be explained by the cognitive function of a tool. A glance at a timeline tells me that one character starts speaking before the other has finished. Give me the same information in a list of starting times and durations and I have to do a little arithmetic. A timeline turns temporal relationships into spatial ones. A layer panel makes the ordering of images visible, and a curve editor turns the evolution of a quantity into a shape that I can inspect and alter. The software is doing some of the work of thinking as well as some of the work of computing.

A representation that makes individual events easy to inspect, however, may be less suited to expressing a rule that applies to all of them. Suppose I want the music to fade a little before every line of dialogue and recover gradually afterwards. For any particular line I can draw the desired volume curve quite easily. What I have some difficulty expressing in a curve editor is the word _every_. Even automatic music ducking can become cumbersome when the amount of attenuation is meant to depend on the loudness of the music, whether the character is whispering, or the dramatic needs of a particular scene.

Call this an _expressiveness tax_: the additional effort required to express an intention in a representation not particularly well suited to it.

The division of labour can impose a similar cost. An animator makes a pair of glasses come into contact, and a sound designer supplies the sound of that contact. Each can concentrate on a craft in which they specialise. Yet between their two tasks a third task has appeared: establishing when the sound ought to occur. In the world being depicted, the collision and the sound are two manifestations of one event. In the production process, they have become independently maintained objects whose consistency must be established. The same problem arises when information passes from one part of a production to another. If a recording is handed over as nothing but an audio file, its recipient may have to recover information about the speaker, the dialogue or its place in the story that the sender already possessed. Some information has to be reconstructed simply because it was lost in transit.

It is tempting to imagine that work exists first and that we subsequently decide how to divide it. Yet in our example it is the decision to time the flash and the clink independently that gives somebody the job of synchronising them. The manner in which we divide work determines, in part, what work there is to do.

Tools, abstractions and specialisation allow people with finite attention, knowledge and resources to undertake projects far beyond the reach of any individual. In overcoming these limitations, they introduce dependencies and intermediate representations of their own. Some of the complexity a production system has to manage is therefore complexity introduced by the system itself. What happens to that complexity when the capabilities of the producer change?

== What If Tools Were Cheap to Make?

People have always been free, in principle, to write their own animation engines, renderers and sound processors. It is usually a rather expensive freedom.

Suppose it takes two minutes to make a particular adjustment by hand and four hours to write a program that makes it automatically. Even if the program takes no time at all to run, the effort of writing it will not pay for itself until the adjustment has been made 120 times. For a small production, it may be entirely sensible to tolerate an awkward interface and make the adjustment manually. The economic merit of automation depends not only on how much work it saves, but on how much work must first be done to make that saving possible.

Now suppose it takes two minutes to write the program.

The reduction in cost makes an entirely different set of production strategies economically feasible. A tool can be worth making for one film, one scene, or even a single effect that lasts a few seconds. Its entire lifetime can coincide with the creative need that brought it into existence.

Cheap toolmaking also allows decisions about tools to be made later, when more information is available. The developers of a general-purpose animation application cannot know that, three years from now, somebody will want the shoulder of a particular two-dimensional character to respond in a particular way to the lighting in a railway waiting room. They can supply more general facilities for colour, lighting and compositing, and leave that person to work out a suitable combination. This is a sensible response to the uncertainty of future demand as well as to the expense of development. If an appropriate tool can instead be made when the need arises, its designer can take advantage of information that could not have been available when the general-purpose application was designed. Even a tool used only once can therefore be valuable.

Such tools are made possible by a different kind of generality. The AI that makes them is itself a general-purpose system, supported by decades of accumulated knowledge and software. A conventional application amortises the cost of building a collection of functions across its users; an AI system can amortise some of the cost of acquiring the ability to build functions. In the former case, the creator inherits a repertoire of operations; in the latter, a means of extending that repertoire as the work develops.

The ability to extend a tool changes where a problem can be solved. An amusing little problem arose during the making of the film. The animation system smoothed the characters' movements to give them a more natural quality. Certain hand shapes, however, were implemented by switching between two separate images rather than by continuously deforming one. Smoothing the transition meant that both images remained partially visible for a while, as though the character had acquired a few extra fingers. One way of dealing with this would have been to adjust the timing of each troublesome animation. The AI took a different approach: it recognised that a hand-shape selector and a body angle, despite both being represented as numbers, called for different interpolation rules.#footnote[
  The actual transformation, for a selector normalised to the interval $[0, 1]$, was $f(u) = u^2 / (u^2 + (1 - u)^2)$. An input of 0.25 becomes 0.1, and 0.75 becomes 0.9, shortening the interval over which both shapes are conspicuously visible.
] By changing the rule for the former, the AI could address the entire class of problems at once.

A problem with a character's fingers was settled by changing the shape of a mathematical function. Where, in a conventional animation package, would I go to make that change? How far down into the workings of the software I can reach is usually a decision somebody else has made for me, long before I encounter the problem. Here even the choice of what to expose to the animator could be made in the course of animating the character.

The freedom to cross these levels of abstraction has a counterpart in the freedom to connect different parts of a production. Returning to the collision example, animation and sound can both refer to a common event while keeping their own means of expressing it. The event establishes the timing; the visual and auditory systems determine how it looks and sounds. If a dramatic effect calls for the sound to arrive a little late, this can be expressed as a delay relative to the shared event. A fact need only be specified once, leaving the expressive choices to each component.

The way the components are connected also determines how much of the work has to be repeated when a creative decision changes. How much of a shot, for instance, do I have to redo if I want to change the light on a character's face?

Suppose I am quite pleased with the way she turns her head, but would like to see how she looks with the light coming from the other side. If all I have kept is the finished picture, I have lost much of the information I need to light her face. If I go all the way back to the instructions for animating her, I may have to simulate the very same movement all over again. For _White Christmas Night_, the AI kept the characters' geometry — the shapes of the characters at each frame — as an intermediate result.#footnote[
  The geometry cache occupied about 5.74 GiB of disk space.
] This made it possible to change the lighting and make some adjustments to the camera without rerunning the character physics.

Caching the result of an expensive computation is a perfectly ordinary thing for a programmer to do. What interests me here is that the choice of _what_ to cache determines which artistic decisions I can afford to reconsider. And I may have very little idea at the outset which parts of a shot I shall be happy with and which I shall want to keep fiddling with.

I doubt I could have made a list in advance of all the tools the AI would need for this film. What strikes me is how often the need for one arose in the course of using another. It would have been rather difficult to ask for a better interpolation rule for hand shapes before seeing the extra fingers.

Following a project through all these small surprises requires the AI to keep track of what it has already built, try it out, notice what goes wrong and revise it as the work develops. In the case of _White Christmas Night_, I find it difficult to say where the development of the animation software ended and the making of the film began.

== The Things That Need Not Be Decided

The value of all this toolmaking becomes particularly clear when we consider the amount of information in a film. Thirty-six minutes of high-definition video contain more than sixty thousand frames and over a hundred million audio sample frames. Uncompressed, its images alone occupy hundreds of gigabytes.#footnote[
  At $1920 times 1080$ pixels, four bytes per pixel and 65,575 frames, the uncompressed image stream occupies 543,905,280,000 bytes, or about 544 GB. Audio is sampled at 48 kHz.
] Nobody would expect a human filmmaker to decide the value of every number in that data. Yet it is surprisingly easy, when thinking about generative AI, to forget just how much of a film need not be independently specified at all.

Consider a snowfall. If there are a thousand visible snowflakes at any given moment, ten seconds of footage at thirty frames per second contain three hundred thousand particle positions. The creator may be interested in how heavily the snow falls, the direction of the wind, the greater speed of nearby flakes and the atmosphere of the scene. Where the 327th snowflake happens to be five seconds into the shot is probably of no interest whatsoever.

Why, then, ask a generative model to produce that information directly?

Much of art-making rests on the possibility of obtaining rich sensory phenomena from a relatively small number of decisions. A score specifies music without specifying a waveform; the description of a movement can determine the changing positions of thousands of vertices; a description of the acoustics of a room can determine how every sound in it reverberates. These are all instances of what might be called generative compression. Unlike ordinary data compression, which begins with an existing body of data, this does not require the creator to produce all the details before finding a shorter way of representing them. It is sufficient to describe a process that produces a satisfactory result.

What is being compressed in this case is the information the creator needs to supply. Whether the character should speak is a creative decision. Given a chosen recording and a convention for lip movement, much of the movement of her mouth can be calculated. The precise initial positions of ordinary snowflakes need not be stipulated in the first place. These are three different kinds of information: independent choices, consequences of choices already made, and details left open. Which category a detail falls into depends on the work: the position of a single snowflake may cease to be incidental the moment the story requires it to land in a character's hand.

Determining a detail is not the same as making an independent decision about it. The positions of the snowflakes must exist in the rendered frames, but there need not have been a separate act of creative judgement corresponding to each one. The creative decisions concern the properties of the snowfall and the rules by which it moves; the positions themselves can follow from those rules. There is no conservation law for decisions.

Compression can also come from relationships between components, rather than from the relationship between a rule and its consequences. The flash and sound of a collision share its timing; the lip movements, subtitles and changes in music volume share parts of the temporal structure of dialogue. Separately producing two things that have information in common can require some of the same information to be specified twice. In information theory, the joint entropy of two random variables is the sum of their individual entropies less their mutual information.#footnote[
  In symbols, $H(X, Y) = H(X) + H(Y) - I(X; Y)$. The mutual information $I(X; Y)$ is the reduction in uncertainty about one variable afforded by knowledge of the other.
] The practical analogue is to represent common information once, and specify differences where they matter.

The expressiveness tax has an information-theoretic aspect, then. A tool unable to express a useful regularity may require the creator to describe its instances separately. A production boundary that prevents information from travelling may require the creator on the other side to reconstruct it. Cheap toolmaking makes it possible to change both the rules by which details are produced and the boundaries across which information is shared. Some of these repeated descriptions can disappear altogether.

Returning to music ducking, though, should we want to make a film in which every line of dialogue is treated according to the same rule?

Perhaps ninety-five out of a hundred lines would benefit from ordinary music ducking, while five call for something more interesting. The music might deliberately overwhelm a voice, remain in the foreground as a character speaks, or suddenly swell at the end of a sentence. How much of the effect of those five lines depends on what we have done with the other ninety-five? A musical motif can acquire meaning through repetition, and a departure from it can be expressive precisely because the listener recognises the pattern. After the music has politely made way for a character all evening, it might be quite a shock to hear her struggling to make herself heard over it.

A shared rule for the ninety-five ordinary lines leaves more attention available for the other five. It also makes the ordinary lines easier to revise: if the music is too loud under them, a change to one rule can correct all ninety-five. The leverage of a common rule lies as much in the ease of revising its consequences as in the ease of producing them.

An important capability of generative AI, therefore, is recognising when something need not be generated by AI. A mathematical relationship can be evaluated, an existing fact can be shared, and an inconsequential detail can be left to an ordinary random process. Much depends, however, on the choice of the rule itself. When the AI devises a common rule for the music, is it discovering a regularity in the film or introducing one?

== What Is Creation For?

In talking so confidently about those five exceptional lines, I have been assuming that I know in advance which five they are. But how would I have come to recognise them as exceptions?

Sometimes, when editing a video, I try an effect simply because I have never used it before. Occasionally the result suggests an approach that had not occurred to me, and I find myself changing parts of the video that I had considered finished. Writing can be much the same. A paragraph written to convey an existing idea may turn out to suggest an entirely different one.

Donald Schön described design as a conversation with the materials one is working with.#cite(<schonDesigningReflectiveConversation1992>) I rather like the word _conversation_ here. By the time I have made a first attempt at what I thought I wanted, I may have a different idea of what I want.

This presents a difficulty for an account of productivity based on reducing the work needed to realise an intention. A keyframe adjusted by hand may suggest a new way of moving a camera. Dragging a sound backwards and forwards on a timeline may reveal a relationship between picture and sound that the creator had never considered. If I automate the work, what becomes of these little occasions for discovery?

Suppose I want to find out how quickly the music should recover after a line of dialogue. If trying a different recovery time means redrawing a hundred volume curves, I shall probably settle for my first reasonable guess. If it means changing a number and playing the scene again, I might try half a dozen alternatives. I might notice, for instance, that when the music comes back immediately after a character asks a question, I get the distinct impression that nobody is going to answer her.

I set out to find a suitable value for a parameter. In the course of looking for it, I have found one of my five exceptional lines.

I would be sorry to lose the opportunity to move the curve about and listen to what happens. I can quite happily dispense with the experience of drawing the same curve another ninety-nine times.

Suppose that discovery suggests another idea: leaving the music low until the other character draws breath to reply. For this one exchange, I could simply set the time by hand. But suppose I replace the recording of the reply. I would like the music to wait for the new intake of breath too.

A moment ago I was varying the length of a delay. Now I want to try making the music respond to an event in another recording. If making a tool is cheap enough, I can try out that relationship almost as readily as I tried out the different delays. The tool with which I conduct an experiment has itself become something I can experiment upon.

It is much easier to tell whether the music came back at the specified instant than whether it _ought_ to have come back then. To answer the latter question I should like to hear the exchange a few times, with the music coming back at different moments. I might even want to hear it once with the music left out altogether.

I would gladly have the AI make a tool that let me switch between these versions while listening to the scene. The little program that checked the subtitles in _White Christmas Night_ helps in a different way. Once I know the words are visible, I can devote more of my attention to whether they give away the answer a moment before the character speaks.

A thought that would hardly have justified hours of technical preparation may well justify a few minutes of playing about. Before being tried, it may not even have been a fully formed thought. A tool can make its user more productive by lowering the cost of discovering what is worth making in the first place.

== Beyond Generation

Margaret Boden's distinction between combinational, exploratory and transformational creativity#cite(<bodenCreativityArtificialIntelligence1998>) offers a way of understanding the two experiments with the music. Trying different recovery times is a small example of exploration: I am finding out what is possible within a set of rules. Making the recovery depend on another character's intake of breath changes those rules. On the modest scale of this one effect, it illustrates the kind of change Boden associates with transformational creativity — a change to the space of possibilities itself.

Digital art offers an especially literal interpretation of this distinction. One can create an unfamiliar movement within an existing animation system, or create a different system for producing movement. One can arrange sounds according to an existing convention, or establish a new relationship between sound and space. One can even connect aspects of the work that had previously been controlled independently, so that changes in music, movement and light take on a new kind of coherence. Creating the conditions for an aesthetic effect can be as much an artistic activity as creating the effect itself.

Algorithmic composition, procedural animation, generative art and experimental media have long situated creativity in the rules that give rise to a work. The difficulty has been the disparity in cost between imagining a new means of expression and acquiring the technical means to realise it. Recent advances in AI are beginning to shorten the distance between them.

This brings us back to the question of whether the AI discovers regularities in a work or imposes them. Either activity can be creative. Finding a common pattern in a set of gestures makes it possible to express those gestures more economically. Inventing a distinctive way in which a character moves may give her a new expressive identity. A style can reside in the rules that produce a series of images as well as in the images themselves.

If style can reside in the mechanisms of production, it is worth considering what this means for the tendency of AI-assisted works to resemble one another. In an experiment with short stories, giving writers access to AI-generated ideas improved the ratings of individual stories while making the stories more similar to one another.#cite(<doshiGenerativeAIEnhances2024>) I would be curious to give a group of filmmakers the same animated scene and access to the same model. Half could ask the model to suggest camera movements. The other half could enlist its help in devising their own ways of controlling the camera. One might want it to follow a character's breathing, another the phrasing of a piece of music. Which set of shots, if either, would look more alike?

Comparing those two groups raises another question about the meaning of productivity. It is one that I find surprisingly difficult to answer in the case of _White Christmas Night_: how much time did the AI save me?

I could try to estimate how long it would have taken me to write all that software myself. The trouble is that, left to my own devices, I would probably never have written most of it.

Or I could take a job I would have done by hand and ask how quickly the AI did it. How long did it take to line up the sound of the glasses clinking with the animation? As it happened, there was nothing to line up.

Other questions seem more promising. Given the same amount of time, how many ways of scoring a scene could I try? What would it cost me to replace two hundred recordings once the shots had been timed? And if I spent the same budget on the film either way, which film would I rather watch? The answers to these questions depend in large part on what the AI makes possible, rather than on what it generates.

What I would like to advocate, then, is the *non-generative participation of generative AI in creative work*.

By _non-generative_, I mean participation in shaping how a work is made rather than the direct production of its content. The AI can create tools, formulate rules, organise information, establish relationships between components, design experiments and devise ways of inspecting their results. These are creative contributions in their own right. The pixels and sounds may subsequently be produced by simulation, rendering, synthesis, a human artist, a generative model, or some combination of these.

Many discussions of AI creativity focus on how well a model can turn a prompt into an image, a piece of music or a video. An equally promising direction is to build environments whose components can be composed and altered, whose information can be accessed at appropriate levels of detail, and whose mechanisms can be changed in the course of using them. The ability to construct and revise such environments deserves to be investigated in its own right.

There is something rather appealing about the prospect that generative AI might bring renewed attention to forms of art that are considerably older than itself. Many creators have ideas for algorithmic composition, procedural imagery or unusual audiovisual relationships without possessing all the knowledge necessary to build the systems involved. The same technology that can generate a painting might help make it possible for someone to invent a new way of painting.

Making a tool has something in common with making a work of art. A work gives form to something that did not previously exist; a tool makes it possible to bring into existence things that were previously difficult to realise. Creating an instance of a possibility and creating the conditions for new possibilities have traditionally been quite distinct activities. As they come to occupy more of the same creative process, the distinction begins to matter less.

What I look forward to, more than the quantity of art that generative AI might produce, is the range of ways of making art that it might make possible.

Generative AI need not turn every creative act into an act of generation. It can also make more non-generative forms of creative work possible.

#bibliography("references.bib")
