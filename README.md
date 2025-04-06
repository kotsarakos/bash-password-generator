# Exercise 1 - Password Generator

This Bash script generates a random password depending on the difficulty level provided by the user.

## 📂 File

- `password_generator.sh`: The main script to generate passwords.

## 🚀 Usage

Give the script execution permissions and run it with one of the three difficulty levels:

```bash
chmod +x password_generator.sh
./password_generator.sh easy
./password_generator.sh medium
./password_generator.sh hard
```

## 🔐 Difficulty Levels

| Level   | Length | Characters Used                  |
|---------|--------|----------------------------------|
| easy    | 8      | Alphabetic only (`a-zA-Z`)       |
| medium  | 12     | Alphabetic + symbols (`.!#`)     |
| hard    | 20     | Alphabetic + more symbols (`.!#@,?^$`) |

## 🧪 Example Output

```bash
$ ./password_generator.sh medium
New Password is: aZ#kFtD!xPq!
```

## ❌ Invalid Input

If the user provides something other than `easy`, `medium`, or `hard`, the script will exit with an error:

```bash
$ ./password_generator.sh weak
Invalid Input. Please Provide Again a Valid Input ("easy", "medium", "hard")
```

## 🛠️ How It Works

- Uses `/dev/urandom` as a source of entropy.
- Uses `tr` to filter the character set.
- Uses `head` to cut the result to the desired length.
- The `generateRandomPassword` function encapsulates the logic.

## 📎 Author

Konstantinos Kotsaras
