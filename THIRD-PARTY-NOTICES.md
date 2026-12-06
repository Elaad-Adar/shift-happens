# Third-party notices

## FrequencyWords word lists

`Sources/ShiftCore/CommonWords.swift` and `windows/src/ShiftCore/CommonWords.cs` contain word lists adapted from
[FrequencyWords](https://github.com/hermitdave/FrequencyWords) by Hermit Dave (2018 subtitle word counts,
`content/2018/en/en_50k.txt` and `content/2018/he/he_50k.txt`).

- License of the word lists: [Creative Commons Attribution-ShareAlike 4.0](https://creativecommons.org/licenses/by-sa/4.0/)
  (CC BY-SA 4.0). The lists in these two files are shared under the same license.
- Changes: only the 5,000 most frequent entries made only of letters (`a`-`z`, or Hebrew letters) are kept, in
  frequency order, without the counts. `scripts/make-common-words.py` makes them.

The rest of Shift Happens is under the MIT license in [LICENSE](LICENSE).
