## Identification of the Topic and Group

### Topic

- **Game Title**: Turtles

### Group

- **Group Designation**: Turtles\_7
- **Members**:
  - [Student Full Name, Student Number]
  - [Student Full Name, Student Number]

### Contribution

| Member Name | Student Number | Contribution (%) | Tasks Performed          |
| ----------- | -------------- | ---------------- | ------------------------ |
| [Name]      | [Number]       | [Percentage]     | [Brief Task Description] |
| [Name]      | [Number]       | [Percentage]     | [Brief Task Description] |

*(Ensure the total contribution sums to 100%.)*

---

## Installation and Execution

### Prerequisites

- SICStus Prolog 4.9 installed.

### Linux Environment

1. Install SICStus Prolog 4.9 by following the instructions on the [official website](https://sicstus.sics.se/).
2. Clone the repository:
   ```bash
   git clone [repository URL]
   cd [repository folder]
   ```
3. Run the game in SICStus Prolog:
   ```bash
   sicstus
   ?- consult('Game.pl').
   ?- play.
   ```

### Windows Environment

1. Install SICStus Prolog 4.9 by following the instructions on the [official website](https://sicstus.sics.se/).
2. Download and unzip the repository files.
3. Open SICStus Prolog and load the game:
   ```
   consult('Game.pl').
   play.
   ```

---

## Description of the Game

- **Game Title**: Turtles
- **Brief Description**: Turtles is a strategic two-player game with a playtime of 15 minutes. Each player controls a team of turtles (by default, 5 per player) with unique attributes: strength, size, and weight. The game revolves around movement, stacking, and pushing mechanics to outmaneuver the opponent.
- **Rules**: Players alternate turns, starting with White, to move their turtles. The goal is to score three turtles by moving them off the far end of the opponent's board. Moves can involve hatching turtles from the nest, advancing on the board, or scoring. Interaction includes pushing and stacking turtles, determined by their attributes. The first player to score three turtles wins. The full rules of the game are accessible through the main menu of the game or [here](https://turtlesgame.xyz/webfull.png).

### References

- [Official Game Website](https://turtlesgame.xyz/)

---

## Considerations for Game Extensions

- **Variable-Sized Boards**: The game now includes functionality to change the board size.
- **Variable Number of Turtles**: The game now includes functionality to change the number of starting turtles.
  - Simplified rules for novice players: [Details]
  - Additional rules for expert players: [Details]
- **Different Views**: Due to the 3D like nature of our game, to address visibility challenges with larger boards, several viewing options have been implemented: right view, left view, and individual column slices. These views ensure players can effectively monitor gameplay even with expanded board configurations.

---

## Game Logic

### Game Configuration Representation

The game configuration includes the following attributes:

- **GameType**: Specifies the players, which can be H (Human), AI1 (Computer on easy mode), AI2 (Computer on medium mode), or AI3 (Computer on hard mode).

- **Length and Depth**: Represent the dimensions of the board.

- **Turtles**: Determines the number of starting turtles for each player.

- **WaitAI**: Indicates whether the game should prompt the user to press Enter during AI turns or automatically proceed to the next turn.

These attributes are used by the `initial_state/2` predicate to set up the initial conditions of the game, including the board size, player types, starting number of turtles, and turn flow preferences.

### Internal Game State Representation

The game state is represented as follows:

- **Game**: A list of turtles, where each turtle is described by its coordinates (L, H, D for X, Y, Z), the turtle number, and the player it belongs to.

- **GameType, Length, Depth, Turtles**: As described in the previous section, these represent the player types, board dimensions, and starting turtle count.

- **CurrentPlayer**: Indicates which player is currently playing (alternates between 1 and 2).

- **PlayerOneAvailablePieces and PlayerTwoAvailablePieces**: Lists of turtle numbers for each player that are unhatched and available to be played.

- **PlayerOneScore and PlayerTwoScore**: The respective scores of the players.

- **View**: The current view type (e.g., right or left).

- **Slice**: The specific column slice being viewed, with 0 indicating the full board.

- **WaitAI**: Determines whether the user must press Enter during AI turns (see the previous section for details).

- **OldGame**: A copy of the previous GameState's Game, used to enforce the rule that the board cannot return to the same state as the previous turn.

- **Examples**:

  - Initial State:
    ```prolog
    GameState = ([], 'H'-'H', 2, 5, 5, 1, ['1','2','3','4','5'], ['1','2','3','4','5'], 0, 0, 'right', 0, true, [])).
    ```
  - Intermediate State:
    ```prolog
    GameState = ([(1,1,2,'2',1), (1,1,3,'4',2), (1,2,3,'3',2)], 'H'-'H', 2, 5, 5, 2, ['3','4'], ['2','5'], 2, 1, 'left', 0, true, [(1,1,1,'2',1), (1,1,3,'4',2), (1,2,3,'3',2)])).
    ```
  - Final State:
    ```prolog
    GameState = ([(1,1,2,'4',2), (2,1,1,'3',2)], 'H'-'H', 2, 5, 5, 2, ['3','4'], ['2','5'], 3, 1, 'left', 0, true, [(1,1,5,'2',1), (1,1,2,'4',2), (2,1,1,'3',2)])).
    ```

### Move Representation

A move is represented as `(Turtle-MovedTurtle, Type)`, where:

- **Turtle**: Represented as `(L, H, D, Piece, Player)`:

  - **L, H, D**: The length, height, and depth coordinates (X, Y, Z).
  - **Piece**: The number of the turtle.
  - **Player**: The player to which the turtle belongs.

- **MovedTurtle**: Identical to Turtle, except with updated coordinates reflecting its new position.

- **Type**: Indicates whether the move is direct (the first in a chain of moves) or indirect (subsequent moves in the chain, e.g., a block was pushed).

These moves are processed by the `move/3` predicate, which applies the rules of movement, stacking, and pushing to determine the resulting game state from the previous game state.

- **Example**:
  ```prolog
  move(CurrentState, Move, NewState).
  ```

### User Interaction

- **Menu System**:
- **Input Validation**:
  - Example:
    ```prolog
    validate_move(Input, ValidMove).
    ```

---

## Conclusions

- **Summary**: 
- **Limitations**: 
- **Future Improvements**:
  - Improvement 1
  - Improvement 2

---

## Bibliography

List all resources used. For ChatGPT or other tools, include the queries made.

- [Book/Article Title], Author, Year.
- [Website/URL]
- ChatGPT queries:
  - "..."
  - "..."

---

