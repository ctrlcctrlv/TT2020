# TT2020

[TT2020](https://github.com/jimmckeeth/TT2020-Typwriter-Font) is an advanced, open source, hyperrealistic, multilingual typewriter font for a new decade.

[PDF Version](TT2020-Docs.pdf) | [THE PROBLEM](#THE-PROBLEM.) | [MY SOLUTION.](#MY-SOLUTION.) | [DOWNLOAD.](#DOWNLOAD.)

## THE PROBLEM.

Most typewriter fonts out there are hopelessly unrealistic—especially the popular freeware ones, most of them made in the early 2000’s.

What's worse, the typewriter is now so old that many (mostly young) people don't even *know* that the output is unrealistic!!

The main problem is that an analog typewriter is incapable of producing the same output every time. Even the IBM Selectric, one of the most mechanically sophisticated typewriters ever produced, is incapable of doing this. However, most people are not trying to imitate an IBM Selectric; instead they are trying to imitate much older typewriters such as the Underwood №5.

I had the idea for this font for a while, but bearing in mind how much work it would be to recreate, and how many other projects I had to do, I put it off & put it off. Then, one day in Q4 2019, I saw *Joker*, a very popular film. At the climax of the film, the eponymous Joker is reading typewritten documents.

![Joker Was Abandoned](images/problem1.webp)

![Joker Penny Fleck](images/problem2.webp)

The absurd lack of realism displayed here let me know that I could put this project off no longer. In case you don't see anything wrong, let me try to help:

- The letters are of different sizes in the first image. That, quite simply, would never happen. Only at the end of the era did typewriters even have changable type elements (“fonts”), certainly the typewriter clumsily being imitated here wouldn't have had them. Look especially at the word «was», that huge ‹a› is completely unrealistic.
- In the second image, there are three ‹N›’s. Yet, they all look exactly the same. A real typewriter can, quite rarely, have one of its letters damaged, or misaligned, such that that letter regularly makes an inferior strike to all the other letters. However, this degree of regularity is *impossible*; could Underwood or Remington have acheived it, they would have leapt for joy. It is therefore clearly a digital facsimile and not a real typewritten document.



If you still can't see it, as [u/Bureaucrat_Conrad on Reddit](https://www.reddit.com/r/typography/comments/ei3gr7/tt2020_is_an_advanced_open_source_hyperrealistic/fcnw7kv/) wasn't able to, simply compare the images in the movie to an old-school typewriter font, [CarbonType](https://www.1001fonts.com/carbontype-font.html), © 2004 Vic Fieger, which has one glyph per character:
![CarbonType  Penny Fleck](images/problem4.webp) ![JJoker Penny Fleck](images/problem2.webp)

It is abundantly clear that this is the font they used, and no typewriter was involved in the production of this scene, even though the documents were the primary object of the scene.

While working on the project, incredibly, another bad typewriter scene intruded upon my life. I don't often sit around and watch movies, so I suppose there are only two possibilities:

1. There are so many of these unrealistic typewritten documents in late-2010’s cinema that almost any movie with a typewritten document in it will be hopelessly unrealistic, *or*
2. The universe, nay, God himself, was urging me on to complete this project in lieu of others I could finish!



Behold, *The Irishman* and its ‹W›’s:

![Irishman W's](images/problem3.webp)

In case you still continue to doubt that I am right about how analog typewriter outlook appears, let me display below a sampling of it before I discuss my solution to this vexing issue.

------

Notice especially the dissimilarity of the «a»’s—
![sampling1](images/sampling1.webp)
(Image courtesy [Texas Christian University—Mary Couts Burnett Library](https://repository.tcu.edu/handle/116099117/25873))

Notice especially the dissimilarity of the CAPITAL LETTERS—
![sampling2](images/sampling2.webp)
(Image courtesy [Theodore Munk](https://munk.org/typecast/2011/03/11/1920-underwood-5/))

------

## MY SOLUTION.

While it would be ideal for the font itself to contain code through which it could create a (near-) infinite number of similar-looking glyphs, that is not possible in an OpenType font.† My first inspiration was *FF Duper*, a plucky little proprietary font developed by Martin Wenzel in 2009. *FF Duper*, however, works via hundreds of GSUB subtables; while I tried to follow Wenzel's lead in this regard, I eventually realized that for my font it was not going to be possible; the layout would be far too slow and the GSUB table far too large.

The solution came to me after an IRC chat with my extremely patient friend Skef Iterum (thank you Skef). Instead of large tables and variable numbers of alternate glyphs, acquiesce, and include *n* (I decided on 9) versions of each glyph, even such glyphs as “space”. Then, define classes *@a1* through *@a9* which include a list of all glyphs in the font. For example, *@a2* begins as:

```text
@a2 = [space.2 exclam.2 quotedbl.2 numbersign.2 dollar.2 percent.2 ampersand.2 quotesingle.2 parenleft.2 parenright.2 asterisk.2plus.2 comma.2 hyphen.2 period.2 slash.2 zero.2 one.2 two.2 three. 2 four.2 five.2 six.2 seven.2 eight.2 nine.2 colon.2 semicolon.2 less.2 equal.2 greater.2 question.2 at.2 A.2 B.2 C.2 D.2 E.2 F.2 G.2 H.2 I.2 J.2 K.2 L.2 M.2 N.2 O.2 P.2 Q.2 …
```

Having these classes, we can then do this:

```python
feature calt {
    lookup calt1 {
        sub @a1 @a1' by @a2;
        sub @a2 @a1' by @a3;
        sub @a3 @a1' by @a4;
        sub @a4 @a1' by @a5;
        sub @a5 @a1' by @a6;
        sub @a6 @a1' by @a7;
        sub @a7 @a1' by @a8;
        sub @a8 @a1' by @a9;
    } calt1;
} calt;
```



And do our layout with a single subtable! This is of course only pseudo-random, but it's, almost all of the time, “good enough,” and with a higher *n* hereon *m* it becomes more and more realistic. Perhaps, indeed, only popular glyphs would need have the full number of *m* versions; “unpopular” glyphs, when a version of index *i* is requested and *i* > *n*, the glyph could simply be a reference to the glyph of index *i* mod *n*.

As it stands though, what we have is good enough for an initial version. The guts of the system only obviously spill out with carefully chosen inputs, e.g.:

![QBEEKEEPINBEEKEEPIN](images/QBEEKEEPINBEEKEEPIN.webp)

![FontForge](images/ff.webp)

The letters highlighted in red and blue are the same because they are nine characters apart. The computer tokenizes the string to glyph-names as 

![Q B.2 E.3 E.4 K.5 E.6 E.7 P.8 I.9 N B.2 E.3 E.4 K.5 E.6 E.7 P.8 I.9 N](images/QB2E3E4K5E6E7P8I9NB2E3E4K5E6E7P8I9N.webp)

Each distinct font style is built from a base font and a base SFD; for the regular style, *TT.sfd* (based on IBM Selectric Pica 10 Pitch), and the italic, *TT_ita.sfd* (based on IBM Selectric Light Italic 12 Pitch).

1. First, we need an SVG of each glyph image. So, we ask FontForge to give us one.
2. We have two choices. We can either
   - write an Inkscape script to roughen up the glyph but keeping it as a vector, or
   - we can export it to PNG and roughen it up as a bitmap. So far all «style»s do the latter, but I haven't ruled out the former forever. The important thing about the script is that it must be pseudo-random, initialized with a seed, so that we get the same output each time for the same seed. Right now, all the scripts are GIMP scripts (or rely on GIMP's plumbling via GEGL), and this means it can take a long time to generate each glyph @ a high DPI, muchless nine versions of each glyph. I'm interested in making a script which would use OpenGL shaders on the input bitmap instead.
3. Re-import the glyph back into FontForge, followed by the other *n* copies of the glyph.
4. Merge the OpenType layout features, the most important one of which is “Contextual Alternates”, («calt»).



† Assuming that one is using one of the commonplace OpenType layout engines of late 2019, such as HarfBuzz.

------

## DOWNLOAD.

[Download all fonts & documentation](https://github.com/ctrlcctrlv/TT2020/archive/master.zip), or:

## ̌DOWNLOAD INDIVIDUAL STYLES.

In general, the TTF is most useful. However, if you will be using my fonts on your website, use the WOFF2 to save on your bandwidth bill. :-)

All of the fonts on this page are licensed under the [SIL Open Font License](https://scripts.sil.org/cms/scripts/page.php?site_id=nrsi&id=OFL#5667e9e4), version 1.1.
These documentation pages are licensed under the [Creative Commons Attribution 3.0 License](https://creativecommons.org/licenses/by/3.0/).

## Base Style

### Regular

![TT2020Base-Regular](images/TT2020Base-Regular.webp) 

* [TT2020Base-Regular.ttf](../dist/TT2020Base-Regular.ttf) 164K
* [TT2020Base-Regular.woff2](../dist/TT2020Base-Regular.woff2) 64K

### Italic

![TT2020Base-Italic](images/TT2020Base-Italic.webp) 

* [TT2020Base-Italic.ttf](../dist/TT2020Base-Italic.ttf) 72K
* [TT2020Base-Italic.woff2](../dist/TT2020Base-Italic.woff2) 32K

## Style B

### Regular

![TT2020StyleB-Regular](images/TT2020StyleB-Regular.webp) 

* [TT2020StyleB-Regular.ttf](../dist/TT2020StyleB-Regular.ttf) 3.5M
* [TT2020StyleB-Regular.woff2](../dist/TT2020StyleB-Regular.woff2) 1.9M

### Italic

![TT2020StyleB-Italic](images/TT2020StyleB-Italic.webp) 

* [TT2020StyleB-Italic.ttf](../dist/TT2020StyleB-Italic.ttf) 4.2M
* [TT2020StyleB-Italic.woff2](../dist/TT2020StyleB-Italic.woff2) 1.9M

## Style D

### Regular

![TT2020StyleD-Regular](images/TT2020StyleD-Regular.webp) 

* [TT2020StyleD-Regular.ttf](../dist/TT2020StyleD-Regular.ttf) 2.9M
* [TT2020StyleD-Regular.woff2](../dist/TT2020StyleD-Regular.woff2) 844K

### Italic

![TT2020StyleD-Italic](images/TT2020StyleD-Italic.webp) 

* [TT2020StyleD-Italic.ttf](../dist/TT2020StyleD-Italic.ttf) 3.7M
* [TT2020StyleD-Italic.woff2](../dist/TT2020StyleD-Italic.woff2) 1.4M

## Style E

### Regular

![TT2020StyleE-Regular](images/TT2020StyleE-Regular.webp) 

* [TT2020StyleE-Regular.ttf](../dist/TT2020StyleE-Regular.ttf) 3.3M
* [TT2020StyleE-Regular.woff2](../dist/TT2020StyleE-Regular.woff2) 1.8M

### Italic

![TT2020StyleE-Italic](images/TT2020StyleE-Italic.webp) 

* [TT2020StyleE-Italic.ttf](../dist/TT2020StyleE-Italic.ttf) 4.1M
* [TT2020StyleE-Italic.woff2](../dist/TT2020StyleE-Italic.woff2) 1.8M

## Style F

### Regular

![TT2020StyleF-Regular](images/TT2020StyleF-Regular.webp) 

* [TT2020StyleF-Regular.ttf](../dist/TT2020StyleF-Regular.ttf) 84M
* [TT2020StyleF-Regular.woff2](../dist/TT2020StyleF-Regular.woff2) 31M
* [TT2020StyleF-Regular-ASCII.ttf](../dist/TT2020StyleF-Regular-ASCII.ttf) 9.0M
* [TT2020StyleF-Regular-ASCII.woff2](../dist/TT2020StyleF-Regular-ASCII.woff2) 3.4M

## Style G

### Regular

![TT2020StyleG-Regular](images/TT2020StyleG-Regular.webp) 

* [TT2020StyleG-Regular.ttf](../dist/TT2020StyleG-Regular.ttf) 96M
* [TT2020StyleG-Regular.woff2](../dist/TT2020StyleG-Regular.woff2) 19M
* [TT2020StyleG-Regular-ASCII.ttf](../dist/TT2020StyleG-Regular-ASCII.ttf) 11M
* [TT2020StyleG-Regular-ASCII.woff2](../dist/TT2020StyleG-Regular-ASCII.woff2) 2.3M

------

[Content © Fredrick R. Brennan, originally released on 1 January 2020](https://github.com/ctrlcctrlv/TT2020)
