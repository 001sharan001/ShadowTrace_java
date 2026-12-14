package com.shadowtrace.dao;

import com.shadowtrace.database.DatabaseConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/** Reads and saves a detective's private note for one case. */
public class CaseNoteDAO {

    public String getNote(int userId, int caseId) throws SQLException {
        String sql = "SELECT note_text FROM detective_case_notes "
                + "WHERE user_id = ? AND case_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, userId);
            statement.setInt(2, caseId);

            try (ResultSet results = statement.executeQuery()) {
                if (results.next()) {
                    return results.getString("note_text");
                }
            }
        }

        return null;
    }

    public boolean saveNote(int userId, int caseId, String note)
            throws SQLException {
        String sql = "INSERT INTO detective_case_notes "
                + "(user_id, case_id, note_text) VALUES (?, ?, ?) "
                + "ON DUPLICATE KEY UPDATE note_text = VALUES(note_text)";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, userId);
            statement.setInt(2, caseId);
            statement.setString(3, note);
            return statement.executeUpdate() > 0;
        }
    }

    public boolean deleteNote(int userId, int caseId) throws SQLException {
        String sql = "DELETE FROM detective_case_notes "
                + "WHERE user_id = ? AND case_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, userId);
            statement.setInt(2, caseId);
            return statement.executeUpdate() > 0;
        }
    }
}
