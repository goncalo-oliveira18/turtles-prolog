## Identification of the Topic and Group

### Topic

- **Game Title**: Turtles

### Group

- **Group Designation**: Turtles\_7
- **Members**:
  - Bruno António Braga de Aguiar, up202205619
  - Pedro Gonçalo Mendes Alves de Oliveira, up202208345

### Contribution

| Member Name | Student Number | Contribution (%) | Tasks Performed          |
| ----------- | -------------- | ---------------- | ------------------------ |
| Bruno      | 202205619       | 50     | [Brief Task Description] |
| Pedro      | 202208345       | 50     | [Brief Task Description] |


---

## Installation and Execution

### Prerequisites

- SICStus Prolog 4.9 installed.

### Linux and Windows Environment

1. Install SICStus Prolog 4.9 by following the instructions on the [official website](https://sicstus.sics.se/) or these if you are a student of FEUP:
    ```txt
    To download SICStus Prolog release 4.9, please visit the following URL:

        http://sicstus.sics.se/sicstus/products4/

    SICStus Prolog is distributed as a self-extracting executable (Windows) resp. a gzipped tar-file (UNIX).  


    Your license information for download 'darwin' is as follows:

    Site name:          student.fe.up.pt
    License code:       6edg-asxr-nobo-bgb5-fz66
    Expiration date:    permanent

    This information is entered either during installation or by modifying your license information after installation.  This is done by typing the following at a command prompt:

    > splm -i student.fe.up.pt
    > splm -a sicstus4.9_darwin permanent 6edg-asxr-nobo-bgb5-fz66


    Your license information for download 'linux' is as follows:

    Site name:          student.fe.up.pt
    License code:       4fa3-asxr-nobo-c5bd-t6k2
    Expiration date:    permanent

    This information is entered either during installation or by modifying your license information after installation.  This is done by typing the following at a command prompt:

    > splm -i student.fe.up.pt
    > splm -a sicstus4.9_linux permanent 4fa3-asxr-nobo-c5bd-t6k2


    Your license information for download 'win32' is as follows:

    Site name:          student.fe.up.pt
    License code:       a5dg-asxr-nobo-b33p-ue2q
    Expiration date:    permanent

    This information is entered either during installation or by modifying your license information after installation.  This is done from the 'Settings' menu item in the SICStus application (spwin.exe).


    By ordering, you confirm that you have read and agreed to the terms of the SICStus Prolog 4 license agreement applicable for your license; see:
        http://sicstus.sics.se/license4-academic.html#EXHD
    ```
2. Download and unzip the game files.
3. Open SICStus Prolog and load the game:
   ```prolog
   consult('Path to src folder/Game.pl').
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
    GameState = ([], 'H'-'H', 2, 5, 5, 1, ['1','2','3','4','5'], ['1','2','3','4','5'], 0, 0, 'right', 0, true, []).
    ```
  - Intermediate State:
    ```prolog
    GameState = ([(1,1,2,'2',1), (1,1,3,'4',2), (1,2,3,'3',2)], 'H'-'H', 2, 5, 5, 2, ['3','4'], ['2','5'], 2, 1, 'left', 0, true, [(1,1,1,'2',1), (1,1,3,'4',2), (1,2,3,'3',2)]).
    ```
  - Final State:
    ```prolog
    GameState = ([(1,1,2,'4',2), (2,1,1,'3',2)], 'H'-'H', 2, 5, 5, 2, ['3','4'], ['2','5'], 3, 1, 'left', 0, true, [(1,1,5,'2',1), (1,1,2,'4',2), (2,1,1,'3',2)]).
    ```

### Move Representation

A move is represented as `(Turtle-MovedTurtle, Type)`, where:

- **Turtle**: Represented as `(L, H, D, Piece, Player)`:

  - **L, H, D**: The length, height, and depth coordinates (X, Y, Z). The coordinate (1, 1, 1) is the left lower front most block.
  - **Piece**: The number of the turtle.
  - **Player**: The player to which the turtle belongs.

- **MovedTurtle**: Identical to Turtle, except with updated coordinates reflecting its new position.

- **Type**: Indicates whether the move is direct (the first in a chain of moves) or indirect (subsequent moves in the chain, e.g., a block was pushed).

These moves are processed by the `move/3` predicate, which applies the rules of movement, stacking, and pushing to determine the resulting game state from the previous game state.

- **Example**:
  ```prolog
  % move(GameState, Move, NewGameState).
  move(([], 'H'-'H', 2, 5, 3, 1, ['1','2','3'], ['1','2','3'], 0, 0, 'right', 0, true, []), 
       ((0, 0, 0, '1', 1)-(1, 1, 1, '1', 1), 'direct'),
       ([(1, 1, 1, '1', 1)], 'H'-'H', 2, 5, 3, 2, ['2','3'], ['1','2','3'], 0, 0, 'right', 0, true, [])).
  ```

### User Interaction

- **Menu System**: The game features different menus tailored for specific purposes:

  - **Start Menu**: Allows players to start the game, read the rules, or quit.
![Start Menu](/StartMenu_img.png)
  - **Player Select Menu**: Enables the selection of player types (Human or AI) and the AI difficulty level.
![Start Menu](/PlayerMenu_img.png)
  - **Game Configuration Menu**: Provides options to adjust game settings, such as board size, the number of starting turtles, and whether to wait on AI moves. It also displays the selected player types using distinct images for each type.
![Start Menu](/ConfigMenu_img.png)
  - **In-Game Menu**: Displays the board at each turn and allows players to change the view or select and move a turtle.
![Start Menu](/Game_img.png)

- **Input Validation**:

  - Move selection: The system generates a list of all valid moves for the current game state and the active player. This list is presented to the player as a numbered selection. The only validation required is ensuring that the number selected by the player corresponds to an entry in this list.
  - Menu navigation: Players input their desired option. The system only checks the first letter of the input to match it with available menu options.

---

## Conclusions

- **Summary**: 
- **Limitations**:
  - Due to the size of the terminal, large boards may be cut off lengthwise, resulting in unusual board displays. This issue cannot be resolved because Prolog does not have access to terminal size information.
  - In the original game, there is a rule stating that if any board configuration is repeated three times, the game ends in a draw. However, this feature was not implemented for several reasons. Implementing it would require storing the board after each turn, leading to a significant increase in data storage requirements. Furthermore, each turn would necessitate checking all prior game states to determine if the current board configuration had already occurred, resulting in considerable inefficiency. Since this scenario rarely occurs, the potential performance drawbacks outweighed the benefits, and the rule was omitted.
- **Future Improvements**:
  - Add save and load functionality to allow players to save their progress and resume the game from a file system.
  - Ensure all menus include a Cancel/Quit option to enhance user flexibility and prevent accidental choices.

---

## Bibliography

- Offitial game website: https://turtlesgame.xyz/
- SWI prolog documentation and examples: https://www.swi-prolog.org/
- SICStus Prolog User’s Manual: https://sicstus.sics.se/sicstus/docs/4.1.1/pdf/sicstus.pdf
- ChatGPT queries:
  - "..."
  - "..."

---
