<p align="center">
  <img src="assets/banner.svg" alt="Bash password generator: easy, 8 letters, about 46 bits of entropy; medium, 12 characters with symbols, about 68 bits; hard, 20 characters with more symbols, about 118 bits" width="100%">
</p>

<p align="center">
  <img alt="Bash" src="https://img.shields.io/badge/Bash-script-818cf8?style=flat-square&labelColor=0a0d1f&logo=gnubash&logoColor=white">
  <img alt="Randomness" src="https://img.shields.io/badge/random-%2Fdev%2Furandom-22d3ee?style=flat-square&labelColor=0a0d1f">
  <img alt="ShellCheck" src="https://img.shields.io/badge/ShellCheck-clean-34d399?style=flat-square&labelColor=0a0d1f">
  <img alt="Tests" src="https://img.shields.io/badge/tests-13%20passing-6366f1?style=flat-square&labelColor=0a0d1f">
</p>

A Bash script that makes random passwords at three levels of strength. The
randomness comes from `/dev/urandom`, the kernel's cryptographic random number
generator, and every password is guaranteed to contain each kind of character
its level asks for.

## Contents

- [Usage](#usage)
- [Levels](#levels)
- [How it works](#how-it-works)
- [Tests](#tests)
- [Project layout](#project-layout)

## Usage

```bash
chmod +x password_generator.sh     # once, if your clone did not keep the mode

./password_generator.sh easy
./password_generator.sh medium
./password_generator.sh hard
```

```
$ ./password_generator.sh medium
New Password is: lxMHYFJxoy#s
```

Options can follow the level:

| Option | What it does |
| --- | --- |
| `-l`, `--length N` | Use N characters instead of the level's length (1 to 10000). |
| `-n`, `--count N` | Print N passwords, one per line. |
| `-q`, `--quiet` | Print only the passwords, without the `New Password is:` label. |
| `-h`, `--help` | Show the help. |

```bash
./password_generator.sh hard --length 32 -q          # one long password, nothing else
./password_generator.sh medium -n 5 -q               # five passwords
./password_generator.sh hard -q | xclip -sel clip    # straight to the clipboard
```

Anything other than a level and these options prints an error on stderr and
exits with status 1:

```
$ ./password_generator.sh weak
Invalid Input. Please Provide Again a Valid Input ("easy", "medium", "hard")
Run 'password_generator.sh --help' for usage.
```

## Levels

| Level | Length | Characters | Always contains | Entropy |
| --- | ---: | --- | --- | ---: |
| `easy` | 8 | `a-z A-Z` | a lowercase and an uppercase letter | about 46 bits |
| `medium` | 12 | letters and `. ! #` | both cases and a symbol | about 68 bits |
| `hard` | 20 | letters and `. ! # @ , ? ^ $` | both cases and a symbol | about 118 bits |

Entropy is the number of bits an attacker has to guess: every extra bit doubles
the number of passwords to try. It is computed from the count of passwords that
follow the level's rule. As a rough guide, under 60 bits is weak against an
offline attack, and over 100 bits is out of reach.

## How it works

1. `tr -dc` reads random bytes from `/dev/urandom` and keeps only the ones in
   the level's character set. `head -c` stops after the number of characters
   needed.
2. The script checks that the password has a lowercase letter, an uppercase
   letter and, for medium and hard, a symbol.
3. If it does not, the password is thrown away and a new one is drawn. Without
   this step, about half of all medium passwords would contain no symbol at all,
   since a symbol is only 3 of the 55 characters.

Drawing again, instead of putting a symbol in a fixed place, keeps every
password that follows the rule equally likely.

`tr` runs with `LC_ALL=C`, so it treats the random input as bytes. Some versions
of `tr`, like the one on macOS, stop with an error on random bytes otherwise.

## Tests

```bash
./test.sh
```

`test.sh` draws 2000 passwords at every level and checks the length, the
characters and that each required kind is there. It also checks the options
and that bad input is rejected:

```
ok    easy: 2000 passwords, 8 characters, every kind present
ok    medium: 2000 passwords, 12 characters, every kind present
ok    hard: 2000 passwords, 20 characters, every kind present
ok    default output has the label
ok    --length changes the length
ok    --count gives that many different passwords
ok    rejects: 'no arguments'
ok    rejects: 'weak'
ok    rejects: 'easy hard'
ok    rejects: 'easy -l'
ok    rejects: 'easy -l abc'
ok    rejects: 'easy -n 0'
ok    rejects: 'hard -l 2'

All tests passed.
```

## Project layout

```
password_generator.sh    the script
test.sh                  the tests
assets/banner.svg        the banner above
```

<br>

<p align="center">
  <sub>Made by <a href="https://github.com/kotsarakos"><b>Konstantinos Kotsaras</b></a> · <a href="https://kotsaras.dev">kotsaras.dev</a></sub>
</p>
