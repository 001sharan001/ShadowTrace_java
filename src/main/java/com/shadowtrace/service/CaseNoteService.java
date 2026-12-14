package com.shadowtrace.service;

import com.shadowtrace.dao.CaseNoteDAO;

import java.sql.SQLException;

/** Checks the note input before asking the database to save it. */
public class CaseNoteService {

    private final CaseNoteDAO caseNoteDAO = new CaseNoteDAO();

    public String getNote(int userId, int caseId) {
        try {
            return caseNoteDAO.getNote(userId, caseId);
        } catch (SQLException e) {
            System.out.println("Could not load your note: " + e.getMessage());
            return null;
        }
    }

    public String saveNote(int userId, int caseId, String note) {
        if (userId <= 0 || caseId <= 0) {
            return "Please choose a valid detective account and case.";
        }
        if (note == null || note.trim().isEmpty()) {
            return "A note cannot be empty.";
        }

        try {
            boolean saved = caseNoteDAO.saveNote(
                    userId, caseId, note.trim());
            return saved ? "Your note has been saved." : "Could not save your note.";
        } catch (SQLException e) {
            System.out.println("Could not save your note: " + e.getMessage());
            return "Could not save your note.";
        }
    }

    public String deleteNote(int userId, int caseId) {
        try {
            boolean deleted = caseNoteDAO.deleteNote(userId, caseId);
            return deleted ? "Your note has been deleted."
                    : "There is no saved note to delete.";
        } catch (SQLException e) {
            System.out.println("Could not delete your note: " + e.getMessage());
            return "Could not delete your note.";
        }
    }
}
