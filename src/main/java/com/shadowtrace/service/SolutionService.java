
package com.shadowtrace.service;

import com.shadowtrace.dao.SolutionDAO;
import com.shadowtrace.model.Solution;
import com.shadowtrace.model.Case;
import java.util.List;

public class SolutionService {

    private SolutionDAO solutionDAO = new SolutionDAO();

    // SUBMIT SOLUTION
    public String submitSolution(int caseId, int userId,
                                 String submittedAnswer) {

        if (caseId <= 0 || userId <= 0) {
            return "Invalid Case ID or User ID!";
        }

        if (submittedAnswer == null || submittedAnswer.trim().isEmpty()) {
            return "Answer cannot be empty!";
        }

        CaseService caseService = new CaseService();

        Case mysteryCase = caseService.getCaseById(caseId);

        if (mysteryCase == null) {
            return "Case not found!";
        }

        EvaluationService evaluationService = new EvaluationService();
        int score = evaluationService.gradeAndSave(caseId, userId,
                submittedAnswer.trim(), List.of(), 0);
        if (score < 0) return "Failed to submit solution!";
        if (evaluationService.isCorrectAnswer(caseId, submittedAnswer)) {
            caseService.updateCaseStatus(caseId, "SOLVED");
            return "Correct Answer! Mystery Solved! Score: " + score;
        }
        return "Incorrect Answer! Keep investigating! Score: " + score;
    }

    // FETCH SOLUTIONS BY CASE ID
    public java.util.List<Solution> getSolutionsByCaseId(int caseId) {

        if (caseId <= 0) {
            return new java.util.ArrayList<>();
        }

        CaseService caseService = new CaseService();

        if (caseService.getCaseById(caseId) == null) {
            return new java.util.ArrayList<>();
        }

        return solutionDAO.getSolutionsByCaseId(caseId);
    }
}
