
package com.shadowtrace.service;

import com.shadowtrace.dao.SuspectDAO;
import com.shadowtrace.model.Suspect;

public class SuspectService {

    private SuspectDAO suspectDAO = new SuspectDAO();

    // Add New Suspect
    public String addSuspect(int caseId, String name, int age,
                             String occupation, String description) {
        return addSuspect(caseId, name, age, occupation, description, false);
    }

    public String addSuspect(int caseId, String name, int age,
                             String occupation, String description, boolean guilty) {

        if (caseId <= 0) {
            return "Invalid Case ID!";
        }

        if (name == null || name.trim().isEmpty()
                || occupation == null || occupation.trim().isEmpty()
                || description == null || description.trim().isEmpty()) {
            return "All suspect details are required!";
        }

        if (age <= 0 || age > 120) {
            return "Invalid age!";
        }

        CaseService caseService = new CaseService();

        if (caseService.getCaseById(caseId) == null) {
            return "Case not found!";
        }

        Suspect suspect = new Suspect(
                0,
                caseId,
                name.trim(),
                age,
                occupation.trim(),
                description.trim(),
                guilty
        );

        boolean added = suspectDAO.addSuspect(suspect);

        if (added) {
            return "Suspect added successfully!";
        }

        return "Failed to add suspect!";
    }

    // View Suspects by Case ID
    public java.util.List<Suspect> getSuspectsByCaseId(int caseId) {

        if (caseId <= 0) {
            return new java.util.ArrayList<>();
        }

        CaseService caseService = new CaseService();

        if (caseService.getCaseById(caseId) == null) {
            return new java.util.ArrayList<>();
        }

        return suspectDAO.getSuspectsByCaseId(caseId);
    }

    // Update Existing Suspect
    public String updateSuspect(int suspectId, String name, int age,
                                String occupation, String description) {

        if (suspectId <= 0) {
            return "Invalid Suspect ID!";
        }

        if (name == null || name.trim().isEmpty()
                || occupation == null || occupation.trim().isEmpty()
                || description == null || description.trim().isEmpty()) {
            return "All suspect details are required!";
        }

        if (age <= 0 || age > 120) {
            return "Invalid age!";
        }

        Suspect suspect = new Suspect(
                suspectId,
                0,
                name.trim(),
                age,
                occupation.trim(),
                description.trim(),
                false
        );

        boolean updated = suspectDAO.updateSuspect(suspect);

        if (updated) {
            return "Suspect updated successfully!";
        }

        return "Suspect not found or update failed!";
    }

    public String deleteSuspect(int suspectId) {
        if (suspectId <= 0) {
            return "Invalid Suspect ID!";
        }

        boolean deleted = suspectDAO.deleteSuspect(suspectId);
        if (deleted) {
            return "Suspect deleted successfully!";
        }

        return "Suspect not found or delete failed!";
    }
}
