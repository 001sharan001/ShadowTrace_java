package com.shadowtrace.service;

import com.shadowtrace.dao.EvaluationDAO;

import java.sql.SQLException;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/** Scores detective submissions and provides progress information. */
public class EvaluationService {
    private final EvaluationDAO evaluationDAO = new EvaluationDAO();

    public boolean isCorrectAnswer(int caseId, String answer) {
        try {
            String correctAnswer = evaluationDAO.correctAnswer(caseId);
            return correctAnswer != null && answer != null
                    && answer.trim().equalsIgnoreCase(correctAnswer.trim());
        } catch (SQLException e) {
            System.out.println("Could not check the answer: " + e.getMessage());
            return false;
        }
    }

    public boolean markKeyEvidence(int clueId, boolean isKeyEvidence) {
        try {
            return evaluationDAO.markKeyEvidence(clueId, isKeyEvidence);
        } catch (SQLException e) {
            System.out.println("Could not update the clue: " + e.getMessage());
            return false;
        }
    }

    public int gradeAndSave(int caseId, int userId, String answer,
                            List<Integer> selectedClueIds,
                            int durationSeconds) {
        try {
            String correctAnswer = evaluationDAO.correctAnswer(caseId);
            if (correctAnswer == null) return -1;
            boolean isCorrect = answer.trim().equalsIgnoreCase(correctAnswer.trim());
            List<Integer> keyClueIds = evaluationDAO.getKeyClueIds(caseId);
            Set<Integer> selectedIds = new HashSet<>(selectedClueIds);
            int evidencePoints = calculateEvidencePoints(keyClueIds, selectedIds);
            int unsupported = countUnsupportedClues(keyClueIds, selectedIds);
            int score = (isCorrect ? 60 : 0) + evidencePoints - (unsupported * 10);
            score = Math.max(0, Math.min(100, score));
            evaluationDAO.saveAttempt(caseId, userId, answer.trim(), isCorrect,
                    score, Math.max(0, durationSeconds), selectedClueIds);
            return score;
        } catch (SQLException e) {
            System.out.println("Could not save the evaluation: " + e.getMessage());
            return -1;
        }
    }

    private int calculateEvidencePoints(List<Integer> keyClueIds,
                                        Set<Integer> selectedClueIds) {
        if (keyClueIds.isEmpty()) return 40;
        long selectedKeyClues = selectedClueIds.stream()
                .filter(keyClueIds::contains).count();
        return (int) Math.round(40.0 * selectedKeyClues / keyClueIds.size());
    }

    private int countUnsupportedClues(List<Integer> keyClueIds,
                                      Set<Integer> selectedClueIds) {
        return (int) selectedClueIds.stream()
                .filter(clueId -> !keyClueIds.contains(clueId)).count();
    }

    public List<String> getLeaderboard() {
        try {
            return evaluationDAO.getLeaderboard();
        } catch (SQLException e) {
            return List.of("Leaderboard unavailable: " + e.getMessage());
        }
    }

    public List<String> getProgress(int userId) {
        try {
            return evaluationDAO.getProgress(userId);
        } catch (SQLException e) {
            return List.of("Progress unavailable: " + e.getMessage());
        }
    }
}
