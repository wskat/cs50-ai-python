python


import itertools
import random


class Minesweeper:
    """
    Minesweeper game representation
    """

    def __init__(self, height=8, width=8, mines=8):
        # Set initial width, height, and number of mines
        self.height = height
        self.width = width
        self.mines = set()

        # Initialize an empty field with no mines
        self.board = [[False for _ in range(self.width)] for _ in range(self.height)]

        # Add mines randomly
        while len(self.mines) < mines:
            i = random.randrange(height)
            j = random.randrange(width)
            if not self.board[i][j]:
                self.mines.add((i, j))
                self.board[i][j] = True

        # At first, player has found no mines
        self.mines_found = set()

    def print(self):
        """Prints a text-based representation of where mines are located."""
        for i in range(self.height):
            print("--" * self.width + "-")
            for j in range(self.width):
                if self.board[i][j]:
                    print("|X", end="")
                else:
                    print("| ", end="")
            print("|")
        print("--" * self.width + "-")

    def is_mine(self, cell):
        i, j = cell
        return self.board[i][j]

    def nearby_mines(self, cell):
        """Returns the number of mines that are within one row and column of a given cell, not including the cell itself."""
        count = 0
        for i in range(cell[0] - 1, cell[0] + 2):
            for j in range(cell[1] - 1, cell[1] + 2):
                if (i, j) == cell:
                    continue
                if 0 <= i < self.height and 0 <= j < self.width:
                    if self.board[i][j]:
                        count += 1
        return count

    def won(self):
        """Checks if all mines have been flagged."""
        return self.mines_found == self.mines


class Sentence:
    """Logical statement about a Minesweeper game."""

    def __init__(self, cells, count):
        self.cells = set(cells)
        self.count = count

    def __eq__(self, other):
        return self.cells == other.cells and self.count == other.count

    def __str__(self):
        return f"{self.cells} = {self.count}"

    def known_mines(self):
        """Returns the set of all cells in self.cells known to be mines."""
        if len(self.cells) == self.count and self.count != 0:
            return self.cells
        return set()

    def known_safes(self):
        """Returns the set of all cells in self.cells known to be safe."""
        if self.count == 0:
            return self.cells
        return set()

    def mark_mine(self, cell):
        """Updates internal knowledge representation given the fact that a cell is known to be a mine."""
        if cell in self.cells:
            self.cells.remove(cell)
            self.count -= 1

    def mark_safe(self, cell):
        """Updates internal knowledge representation given the fact that a cell is known to be safe."""
        if cell in self.cells:
            self.cells.remove(cell)


class MinesweeperAI:
    """Minesweeper game player."""

    def __init__(self, height=8, width=8):
        self.height = height
        self.width = width
        self.moves_made = set()
        self.mines = set()
        self.safes = set()
        self.knowledge = []

    def mark_mine(self, cell):
        """Marks a cell as a mine, and updates all knowledge to mark that cell as a mine as well."""
        self.mines.add(cell)
        for sentence in self.knowledge:
            sentence.mark_mine(cell)

    def mark_safe(self, cell):
        """Marks a cell as safe, and updates all knowledge to mark that cell as safe as well."""
        self.safes.add(cell)
        for sentence in self.knowledge:
            sentence.mark_safe(cell)

    def add_knowledge(self, cell, count):
        """
        Called when the Minesweeper board tells us, for a given safe cell,
        how many neighboring cells have mines in them.
        """
        self.moves_made.add(cell)
        self.mark_safe(cell)

        # Create a new sentence with the neighboring cells
        neighbors = set()
        for i in range(cell[0] - 1, cell[0] + 2):
            for j in range(cell[1] - 1, cell[1] + 2):
                if (i, j) != cell and 0 <= i < self.height and 0 <= j < self.width:
                    neighbors.add((i, j))

        # Create a new sentence and add it to knowledge
        new_sentence = Sentence(neighbors, count)
        self.knowledge.append(new_sentence)

        # Mark known safes and mines
        for sentence in self.knowledge:
            for mine in sentence.known_mines():
                self.mark_mine(mine)
            for safe in sentence.known_safes():
                self.mark_safe(safe)

        # Inference: Check for new sentences based on existing knowledge
        self.infer_knowledge()

    def infer_knowledge(self):
        """Infers new knowledge from existing sentences."""
        new_knowledge = []
        for sentence in self.knowledge:
            if sentence.cells:
                new_knowledge.append(sentence)

        # Generate new sentences based on existing knowledge
        for sentence in new_knowledge:
            for other_sentence in new_knowledge:
                if sentence != other_sentence and sentence.cells.issubset(other_sentence.cells):
                    new_count = other_sentence.count - len(sentence.cells)
                    new_cells = other_sentence.cells - sentence.cells
                    if new_count >= 0:
                        self.knowledge.append(Sentence(new_cells, new_count))

    def make_safe_move(self):
        """Returns a safe cell to choose on the Minesweeper board."""
        for cell in self.safes:
            if cell not in self.moves_made:
                return cell
        return None

    def make_random_move(self):
        """Returns a move to make on the Minesweeper board."""
        possible_moves = [(i, j) for i in range(self.height) for j in range(self.width) 
                          if (i, j) not in self.moves_made and (i, j) not in self.mines]
        if possible_moves:
            return random.choice(possible_moves)
        return None
