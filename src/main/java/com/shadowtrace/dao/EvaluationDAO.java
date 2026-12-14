package com.shadowtrace.dao;

import com.shadowtrace.database.DatabaseConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/** Database operations used by the evaluation features. */
public class EvaluationDAO {

    public boolean markKeyEvidence(int clueId, boolean isKeyEvidence)
            throws SQLException {
        String sql = "UPDATE clues SET is_key_evidence = ? WHERE clue_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setBoolean(1, isKeyEvidence);
            statement.setInt(2, clueId);
            return statement.executeUpdate() > 0;
        }
    }

    /** Gets the answer for grading; detective views must not display it. */
    public String correctAnswer(int caseId) throws SQLException {
        String sql = "SELECT correct_answer FROM cases WHERE case_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, caseId);

            try (ResultSet results = statement.executeQuery()) {
                if (results.next()) {
                    return results.getString("correct_answer");
                }
            }
        }

        return null;
    }

    public List<Integer> getKeyClueIds(int caseId) throws SQLException {
        List<Integer> clueIds = new ArrayList<>();
        String sql = "SELECT clue_id FROM clues "
                + "WHERE case_id = ? AND is_key_evidence = TRUE";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, caseId);

            try (ResultSet results = statement.executeQuery()) {
                while (results.next()) {
                    clueIds.add(results.getInt("clue_id"));
                }
            }
        }

        return clueIds;
    }

    /** Saves one detective answer and selected evidence. */
    public int saveAttempt(int caseId, int userId, String answer,
                           boolean isCorrect, int score, int durationSeconds,
                           List<Integer> selectedClueIds)
            throws SQLException {
        String sql = "INSERT INTO solutions "
                + "(case_id, user_id, submitted_answer, is_correct, score, "
                + "duration_seconds) VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(
                     sql, Statement.RETURN_GENERATED_KEYS)) {
            statement.setInt(1, caseId);
            statement.setInt(2, userId);
            statement.setString(3, answer);
            statement.setBoolean(4, isCorrect);
            statement.setInt(5, score);
            statement.setInt(6, durationSeconds);
            statement.executeUpdate();

            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (!keys.next()) {
                    throw new SQLException("Attempt ID was not returned.");
                }

                int solutionId = keys.getInt(1);
                saveSelectedClues(connection, solutionId, selectedClueIds);
                return solutionId;
            }
        }
    }

    private void saveSelectedClues(Connection connection, int solutionId,
                                   List<Integer> clueIds) throws SQLException {
        String sql = "INSERT INTO solution_evidence (solution_id, clue_id) "
                + "VALUES (?, ?)";

        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            for (int clueId : clueIds) {
                statement.setInt(1, solutionId);
                statement.setInt(2, clueId);
                statement.addBatch();
            }
            statement.executeBatch();
        }
    }

    public List<String> getLeaderboard() throws SQLException {
        List<String> rows = new ArrayList<>();
        String sql = "SELECT u.user_id, u.username, "
                + "SUM(best.score) AS points, SUM(best.attempts) AS attempts, "
                + "SUM(best.is_correct) AS solved "
                + "FROM users u JOIN ("
                + "SELECT user_id, case_id, COUNT(*) AS attempts, "
                + "MAX(CASE WHEN score = 0 AND is_correct = TRUE "
                + "AND duration_seconds = 0 "
                + "THEN 100 ELSE score END) AS score, "
                + "MAX(is_correct) AS is_correct FROM solutions "
                + "GROUP BY user_id, case_id) best "
                + "ON u.user_id = best.user_id "
                + "GROUP BY u.user_id, u.username "
                + "ORDER BY points DESC, solved DESC";

        try (Connection connection = DatabaseConnection.getConnection();
             Statement statement = connection.createStatement();
             ResultSet results = statement.executeQuery(sql)) {
            while (results.next()) {
                rows.add(results.getString("username")
                        + " (#" + results.getInt("user_id") + ")"
                        + " | best-case points " + results.getInt("points")
                        + " | attempts " + results.getInt("attempts")
                        + " | cases solved " + results.getInt("solved"));
            }
        }

        return rows;
    }

    public List<String> getProgress(int userId) throws SQLException {
        List<String> rows = new ArrayList<>();
        String sql = "SELECT c.title, "
                + "CASE WHEN s.score = 0 AND s.is_correct = TRUE "
                + "AND s.duration_seconds = 0 "
                + "THEN 100 ELSE s.score END AS displayed_score, "
                + "s.is_correct, "
                + "s.duration_seconds, s.submitted_at "
                + "FROM solutions s JOIN cases c ON c.case_id = s.case_id "
                + "WHERE s.user_id = ? ORDER BY s.submitted_at DESC";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, userId);

            try (ResultSet results = statement.executeQuery()) {
                while (results.next()) {
                    String answerStatus = results.getBoolean("is_correct")
                            ? "solved" : "not solved";
                    rows.add(results.getString("title")
                            + " | " + results.getInt("displayed_score") + " pts"
                            + " | " + answerStatus
                            + " | " + formatDuration(results.getInt("duration_seconds"))
                            + " | " + results.getTimestamp("submitted_at"));
                }
            }
        }

        return rows;
    }

    private String formatDuration(int durationSeconds) {
        if (durationSeconds == 0) {
            return "time not recorded";
        }
        return durationSeconds + " sec";
    }

}
