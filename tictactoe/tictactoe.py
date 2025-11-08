"""
Tic Tac Toe Player
"""

import math
import copy

X = "X"
O = "O"
EMPTY = None


def initial_state():
    """
    Returns starting state of the board.
    """
    return [[EMPTY, EMPTY, EMPTY],
            [EMPTY, EMPTY, EMPTY],
            [EMPTY, EMPTY, EMPTY]]


def player(board):
    """
    Returns player who has the next turn on a board.
    """
    countx = sum(row.count(X) for row in board)
    counto = sum(row.count(O) for row in board)

    return O if countx > counto else X


def actions(board):
    """
    Returns set of all possible actions (i, j) available on the board.
    """
    return {(row, col) for row in range(3) for col in range(3) if board[row][col] == EMPTY}


def result(board, action):
    """
    Returns the board that results from making move (i, j) on the board.
    """
    if action not in actions(board):
        raise Exception("Invalid action")
    
    row, col = action
    board_copy = copy.deepcopy(board)
    board_copy[row][col] = player(board)
    return board_copy


def check_row(board, player):
    return any(all(cell == player for cell in row) for row in board)


def check_col(board, player):
    return any(all(board[row][col] == player for row in range(3)) for col in range(3))


def check_diag(board, player):
    return all(board[i][i] == player for i in range(3)) or all(board[i][2 - i] == player for i in range(3))


def winner(board):
    """
    Returns the winner of the game, if there is one.
    """
    for player in [X, O]:
        if check_row(board, player) or check_col(board, player) or check_diag(board, player):
            return player
    return None


def terminal(board):
    """
    Returns True if game is over, False otherwise.
    """
    return winner(board) is not None or all(cell is not EMPTY for row in board for cell in row)


def utility(board):
    """
    Returns 1 if X has won the game, -1 if O has won, 0 otherwise.
    """
    win = winner(board)
    if win == X:
        return 1
    elif win == O:
        return -1
    else:
        return 0


def minimax(board):
    """
    Returns the optimal action for the current player on the board.
    """
    # Implement the minimax algorithm here
    current_player = player(board)

    def max_value(board):
        if terminal(board):
            return utility(board)
        v = -math.inf
        for action in actions(board):
            v = max(v, min_value(result(board, action)))
        return v

    def min_value(board):
        if terminal(board):
            return utility(board)
        v = math.inf
        for action in actions(board):
            v = min(v, max_value(result(board, action)))
        return v

    optimal_action = None
    if current_player == X:
        value = -math.inf
        for action in actions(board):
            new_value = min_value(result(board, action))
            if new_value > value:
                value = new_value
                optimal_action = action
    else:
        value = math.inf
        for action in actions(board):
            new_value = max_value(result(board, action))
            if new_value < value:
                value = new_value
                optimal_action = action
    
    return optimal_action