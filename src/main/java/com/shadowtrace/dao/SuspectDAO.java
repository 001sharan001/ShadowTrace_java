
package com.shadowtrace.dao;

import com.shadowtrace.database.DatabaseConnection;
import com.shadowtrace.model.Suspect;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.List;
import java.util.ArrayList;

public class SuspectDAO {

    // Add New Suspect
    public boolean addSuspect(Suspect suspect) {

        String query = "INSERT INTO suspects "
                + "(case_id, name, age, occupation, description, is_guilty) "
                + "VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(query)) {

            statement.setInt(1, suspect.getCaseId());
            statement.setString(2, suspect.getName());
            statement.setInt(3, suspect.getAge());
            statement.setString(4, suspect.getOccupation());
            statement.setString(5, suspect.getDescription());
            statement.setBoolean(6, suspect.isGuilty());

            int rowsInserted = statement.executeUpdate();

            return rowsInserted > 0;

        } catch (Exception e) {

            System.out.println("Adding suspect failed: " + e.getMessage());
            return false;
        }
    }

    // View Suspects by Case ID
    public List<Suspect> getSuspectsByCaseId(int caseId) {

        List<Suspect> suspects = new ArrayList<>();

        String query = "SELECT * FROM suspects WHERE case_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(query)) {

            statement.setInt(1, caseId);

            try (java.sql.ResultSet result = statement.executeQuery()) {

                while (result.next()) {

                    Suspect suspect = new Suspect(
                            result.getInt("suspect_id"),
                            result.getInt("case_id"),
                            result.getString("name"),
                            result.getInt("age"),
                            result.getString("occupation"),
                            result.getString("description"),
                            result.getBoolean("is_guilty")
                    );

                    suspects.add(suspect);
                }
            }

        } catch (Exception e) {

            System.out.println("Fetching suspects failed: " + e.getMessage());
        }

        return suspects;
    }

    // Update Existing Suspect
    public boolean updateSuspect(Suspect suspect) {

        String query = "UPDATE suspects SET name = ?, age = ?, "
                + "occupation = ?, description = ? "
                + "WHERE suspect_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(query)) {

            statement.setString(1, suspect.getName());
            statement.setInt(2, suspect.getAge());
            statement.setString(3, suspect.getOccupation());
            statement.setString(4, suspect.getDescription());
            statement.setInt(5, suspect.getSuspectId());

            int rowsUpdated = statement.executeUpdate();

            return rowsUpdated > 0;

        } catch (Exception e) {

            System.out.println("Updating suspect failed: " + e.getMessage());
            return false;
        }
    }

    public boolean deleteSuspect(int suspectId) {
        String query = "DELETE FROM suspects WHERE suspect_id = ?";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(query)) {
            statement.setInt(1, suspectId);
            return statement.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("Deleting suspect failed: " + e.getMessage());
            return false;
        }
    }
}
