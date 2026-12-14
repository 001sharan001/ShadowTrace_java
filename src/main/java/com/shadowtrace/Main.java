package com.shadowtrace;

import com.shadowtrace.model.Case;
import com.shadowtrace.model.Clue;
import com.shadowtrace.model.Suspect;
import com.shadowtrace.model.Solution;
import com.shadowtrace.model.User;
import com.shadowtrace.service.CaseService;
import com.shadowtrace.service.CaseNoteService;
import com.shadowtrace.service.ClueService;
import com.shadowtrace.service.EvaluationService;
import com.shadowtrace.service.SuspectService;
import com.shadowtrace.service.SolutionService;
import com.shadowtrace.service.UserService;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Scanner;
import java.util.Set;

/** Runs the ShadowTrace detective menus. */
public class Main {

    private static final Scanner scanner = new Scanner(System.in);
    private static final UserService userService = new UserService();
    private static final CaseService caseService = new CaseService();
    private static final ClueService clueService = new ClueService();
    private static final SuspectService suspectService = new SuspectService();
    private static final SolutionService solutionService = new SolutionService();
    private static final EvaluationService evaluationService = new EvaluationService();
    private static final CaseNoteService caseNoteService = new CaseNoteService();

    private static int currentUserId;

    public static void main(String[] args) {
        User currentUser = null;
        printWelcomeBanner();

        while (true) {
            printMainMenu(currentUser);
            int choice = readNumber("Enter your choice: ");

            if (currentUser == null) {
                currentUser = handleSignedOutChoice(choice);
            } else {
                currentUser = handleSignedInChoice(choice, currentUser);
            }
        }
    }

    private static void printWelcomeBanner() {
        System.out.println();
        System.out.println("========================================");
        System.out.println("          WELCOME TO SHADOWTRACE");
        System.out.println("       THE TRUTH IS HIDDEN IN CLUES");
        System.out.println("========================================");
    }

    private static void printMainMenu(User currentUser) {
        System.out.println("\n========================================");
        System.out.println("             MAIN MENU");
        System.out.println("========================================");

        if (currentUser == null) {
            System.out.println("1. Register");
            System.out.println("2. Login");
            System.out.println("3. Case Management");
            System.out.println("4. Leaderboard");
            System.out.println("5. Exit");
        } else {
            System.out.println("Signed in as: " + currentUser.getUsername());
            System.out.println("----------------------------------------");
            System.out.println("1. Case Management");
            System.out.println("2. View my progress");
            System.out.println("3. Leaderboard");
            System.out.println("4. Logout");
            System.out.println("5. Exit");

        }

        System.out.println("========================================");
    }

    private static User handleSignedOutChoice(int choice) {
        switch (choice) {
            case 1 -> registerUser();
            case 2 -> { return loginUser(); }
            case 3 -> showCaseManagementMenu(null);
            case 4 -> printLeaderboard();
            case 5 -> System.exit(0);
            default -> System.out.println("Choose one of the listed options.");
        }

        return null;
    }

    private static User handleSignedInChoice(int choice, User currentUser) {
        switch (choice) {
            case 1 -> showCaseManagementMenu(currentUser);
            case 2 -> printRows(evaluationService.getProgress(currentUser.getUserId()));
            case 3 -> printLeaderboard();
            case 4 -> { currentUserId = 0; return null; }
            case 5 -> System.exit(0);
            default -> System.out.println("Choose one of the listed options.");
        }
        return currentUser;
    }
    private static void registerUser() {
        String username = readLine("Username: ");
        String email = readLine("Email: ");
        String password = readLine("Password: ");

        System.out.println(userService.register(username, email, password));
        System.out.println("New accounts are detectives.");
    }

    private static User loginUser() {
        String email = readLine("Email: ");
        String password = readLine("Password: ");
        User user = userService.login(email, password);

        if (user == null) {
            System.out.println("Login failed.");
            return null;
        }

        currentUserId = user.getUserId();
        System.out.println("Welcome, " + user.getUsername() + ".");
        return user;
    }

    private static void browseCases(boolean canPlay) {
        List<Case> allCases = caseService.getAllCases();

        if (allCases.isEmpty()) {
            System.out.println("No cases are available.");
            return;
        }

        String searchTerm = readLine(
                "Search by title or keyword (press Enter to show all): ").trim();
        String difficultyFilter = readLine(
                "Difficulty (EASY, MEDIUM, HARD, or Enter for all): ").trim();
        List<Case> matchingCases = allCases.stream()
                .filter(mysteryCase -> matchesSearch(mysteryCase, searchTerm))
                .filter(mysteryCase -> matchesDifficulty(
                        mysteryCase, difficultyFilter))
                .toList();

        printCases(matchingCases);

        if (matchingCases.isEmpty()) {
            System.out.println("No cases match those filters.");
            return;
        }

        String prompt = canPlay
                ? "Case number to inspect or play (0 to return): "
                : "Case number to inspect (0 to return): ";
        int caseNumber = readNumber(prompt);

        if (caseNumber <= 0) {
            return;
        }

        if (caseNumber > matchingCases.size()) {
            System.out.println("That case number is not in the list.");
            return;
        }

        Case selectedCase = matchingCases.get(caseNumber - 1);
        showCaseDetails(selectedCase, canPlay);
    }

    private static boolean matchesSearch(Case mysteryCase, String searchTerm) {
        if (searchTerm.isEmpty()) {
            return true;
        }

        String searchableText = mysteryCase.getTitle() + " "
                + mysteryCase.getDescription() + " "
                + mysteryCase.getCategory();

        return searchableText.toLowerCase(Locale.ROOT)
                .contains(searchTerm.toLowerCase(Locale.ROOT));
    }

    private static boolean matchesDifficulty(Case mysteryCase,
                                             String difficultyFilter) {
        return difficultyFilter.isEmpty()
                || mysteryCase.getDifficulty().equalsIgnoreCase(difficultyFilter);
    }

    private static void printCases(List<Case> mysteryCases) {
        System.out.println();
        System.out.printf("%-5s | %-34s | %-12s | %-10s | %-12s%n",
                "NO.", "CASE TITLE", "CATEGORY", "DIFFICULTY", "STATUS");
        System.out.println("------+------------------------------------+--------------+------------+--------------");

        for (int index = 0; index < mysteryCases.size(); index++) {
            Case mysteryCase = mysteryCases.get(index);
            System.out.printf("%-5d | %-34s | %-12s | %-10s | %-12s%n",
                    index + 1,
                    mysteryCase.getTitle(),
                    mysteryCase.getCategory(),
                    mysteryCase.getDifficulty(),
                    mysteryCase.getStatus());
        }
    }

    private static void showCaseDetails(Case mysteryCase, boolean canPlay) {
        int caseId = mysteryCase.getCaseId();

        printSectionHeading("CASE FILE");
        System.out.println("Title      : " + mysteryCase.getTitle());
        System.out.println("Category   : " + mysteryCase.getCategory());
        System.out.println("Difficulty : " + mysteryCase.getDifficulty());
        System.out.println("Status     : " + mysteryCase.getStatus());

        printSectionHeading("CASE DESCRIPTION");
        System.out.println(mysteryCase.getDescription());

        List<Clue> availableClues = clueService
                .getCluesByCaseId(caseId)
                .stream()
                .filter(clue -> !clue.isHidden())
                .toList();
        printClues(availableClues);
        printSuspects(caseId);

        if (canPlay && !mysteryCase.getStatus().equalsIgnoreCase("SOLVED")) {
            playCase(caseId, availableClues);
        } else if (!canPlay) {
            System.out.println("Log in as a detective to submit an evaluation.");
        }
    }

    private static void printClues(List<Clue> clues) {
        printSectionHeading("AVAILABLE CLUES");

        if (clues.isEmpty()) {
            System.out.println("No clues have been added to this case yet.");
            return;
        }

        for (Clue clue : clues) {
            System.out.println("Clue ID: " + clue.getClueId());
            System.out.println("Title  : " + clue.getClueTitle());
            System.out.println("Finding: " + clue.getClueDescription());
            System.out.println("----------------------------------------");
        }
    }

    private static void printSuspects(int caseId) {
        List<Suspect> suspects = suspectService.getSuspectsByCaseId(caseId);

        if (suspects.isEmpty()) {
            printSectionHeading("PERSONS OF INTEREST");
            System.out.println("No suspects have been added to this case yet.");
            return;
        }

        printSectionHeading("PERSONS OF INTEREST");
        for (int index = 0; index < suspects.size(); index++) {
            Suspect suspect = suspects.get(index);
            System.out.println("Suspect " + (index + 1));
            System.out.println("Name       : " + suspect.getName());
            System.out.println("Occupation : " + suspect.getOccupation());
            System.out.println("Background : " + suspect.getDescription());
            System.out.println("----------------------------------------");
        }
    }

    private static void playCase(int caseId, List<Clue> availableClues) {
        long startTime = System.currentTimeMillis();
        printSectionHeading("SUBMIT YOUR CONCLUSION");
        String answer = readLine("Who is responsible? ");
        System.out.println("Select the clue IDs that support your conclusion.");
        System.out.println("Enter IDs separated by commas, or leave blank if none apply.");
        List<Integer> selectedClueIds = readClueIds(readLine("Evidence IDs: "), availableClues);
        int durationSeconds = (int) ((System.currentTimeMillis() - startTime) / 1000);
        int score = evaluationService.gradeAndSave(caseId, currentUserId, answer, selectedClueIds, durationSeconds);
        if (score < 0) { System.out.println("Submission could not be saved."); return; }
        System.out.println("Evaluation score: " + score + " / 100");
        System.out.println("Time taken: " + durationSeconds + " seconds.");
        if (evaluationService.isCorrectAnswer(caseId, answer)) {
            System.out.println(caseService.updateCaseStatus(caseId, "SOLVED"));
            System.out.println("Correct answer. Case solved!");
        } else {
            System.out.println("That answer is incorrect. Review the case clues and try again.");
        }
    }
    private static List<Integer> readClueIds(String input,
                                             List<Clue> availableClues) {
        Set<Integer> validClueIds = new HashSet<>();
        for (Clue clue : availableClues) {
            validClueIds.add(clue.getClueId());
        }

        List<Integer> selectedClueIds = new ArrayList<>();
        for (String value : input.split(",")) {
            try {
                int clueId = Integer.parseInt(value.trim());
                if (validClueIds.contains(clueId)
                        && !selectedClueIds.contains(clueId)) {
                    selectedClueIds.add(clueId);
                }
            } catch (NumberFormatException ignored) {
                // Ignore values that are not valid numbers.
            }
        }

        return selectedClueIds;
    }

    private static void showCaseManagementMenu(User currentUser) {
        while (true) {
            System.out.println("\n===== CASE MANAGEMENT =====");
            System.out.println("1. Create New Case");
            System.out.println("2. View All Cases");
            System.out.println("3. View Case Details");
            System.out.println("4. Update Case Status");
            System.out.println("5. Suspect Management");
            System.out.println("6. Clue Management");
            System.out.println("7. Solution Management");
            System.out.println("8. My Case Notes");
            System.out.println("9. Back to Main Menu");

            int choice = readNumber("Enter your choice: ");
            switch (choice) {
                case 1 -> runIfLoggedIn(currentUser, Main::createCase);
                case 2 -> viewAllCases();
                case 3 -> browseCases(false);
                case 4 -> runIfLoggedIn(currentUser, Main::updateCaseStatus);
                case 5 -> {
                    if (isLoggedIn(currentUser)) showSuspectManagementMenu();
                    else showLoginRequiredMessage();
                }
                case 6 -> {
                    if (isLoggedIn(currentUser)) showClueManagementMenu();
                    else showLoginRequiredMessage();
                }
                case 7 -> showSolutionManagementMenu(currentUser);
                case 8 -> runIfLoggedIn(
                        currentUser, () -> manageCaseNotes(currentUser));
                case 9 -> { return; }
                default -> System.out.println("Choose one of the listed options.");
            }
        }
    }

    private static void manageCaseNotes(User currentUser) {
        int caseId = readActiveCaseId();
        if (caseId <= 0) {
            return;
        }

        Case selectedCase = caseService.getCaseById(caseId);
        if (selectedCase == null) {
            System.out.println("Case not found.");
            return;
        }

        while (true) {
            printSectionHeading("MY CASE NOTES - " + selectedCase.getTitle());
            String savedNote = caseNoteService.getNote(
                    currentUser.getUserId(), caseId);

            if (savedNote == null || savedNote.isBlank()) {
                System.out.println("You have not written a note for this case yet.");
            } else {
                System.out.println("Your note:");
                System.out.println(savedNote);
            }

            System.out.println("\n1. Add or update my note");
            System.out.println("2. Delete my note");
            System.out.println("3. Back to Case Management");

            int choice = readNumber("Enter your choice: ");
            switch (choice) {
                case 1 -> {
                    String note = readLine("Write your note: ");
                    System.out.println(caseNoteService.saveNote(
                            currentUser.getUserId(), caseId, note));
                }
                case 2 -> {
                    if (readYesNo("Delete your note for this case? (y/n): ")) {
                        System.out.println(caseNoteService.deleteNote(
                                currentUser.getUserId(), caseId));
                    }
                }
                case 3 -> { return; }
                default -> System.out.println("Choose one of the listed options.");
            }
        }
    }

    private static boolean isLoggedIn(User user) {
        return user != null;
    }

    private static void runIfLoggedIn(User user, Runnable action) {
        if (!isLoggedIn(user)) {
            showLoginRequiredMessage();
            return;
        }
        action.run();
    }

    private static void showLoginRequiredMessage() {
        System.out.println("Please log in to use this option.");
    }

    private static void viewAllCases() {
        printSectionHeading("ALL ACTIVE CASES");
        List<Case> activeCases = caseService.getAllCases();

        if (activeCases.isEmpty()) {
            System.out.println("No cases are available.");
            return;
        }

        printCases(activeCases);
    }

    private static void updateCaseStatus() {
        int caseId = readActiveCaseId();
        if (caseId <= 0) {
            return;
        }

        System.out.println("Available statuses: OPEN, IN_PROGRESS, SOLVED");
        String status = readLine("New status: ");
        System.out.println(caseService.updateCaseStatus(caseId, status));
    }

    private static void showSuspectManagementMenu() {
        while (true) {
            System.out.println("\n===== SUSPECT MANAGEMENT =====");
            System.out.println("1. Add New Suspect");
            System.out.println("2. View Suspects by Case");
            System.out.println("3. Update Suspect");
            System.out.println("4. Delete Suspect");
            System.out.println("5. Back to Case Management");

            int choice = readNumber("Enter your choice: ");
            switch (choice) {
                case 1 -> addSuspect();
                case 2 -> viewSuspects();
                case 3 -> updateSuspect();
                case 4 -> deleteSuspect();
                case 5 -> { return; }
                default -> System.out.println("Choose one of the listed options.");
            }
        }
    }

    private static void viewSuspects() {
        int caseId = readActiveCaseId();
        if (caseId <= 0) {
            return;
        }

        List<Suspect> suspects = suspectService.getSuspectsByCaseId(caseId);
        if (suspects.isEmpty()) {
            System.out.println("No suspects found for this case.");
            return;
        }

        printSuspectRecords(suspects);
    }

    private static void printSuspectRecords(List<Suspect> suspects) {
        printSectionHeading("SUSPECT RECORDS");
        for (Suspect suspect : suspects) {
            System.out.println("Suspect ID : " + suspect.getSuspectId());
            System.out.println("Name       : " + suspect.getName());
            System.out.println("Age        : " + suspect.getAge());
            System.out.println("Occupation : " + suspect.getOccupation());
            System.out.println("Description: " + suspect.getDescription());
            System.out.println("----------------------------------------");
        }
    }

    private static void updateSuspect() {
        int suspectId = readNumber("Suspect ID to update: ");
        String name = readLine("New name: ");
        int age = readNumber("New age: ");
        String occupation = readLine("New occupation: ");
        String description = readLine("New description: ");

        System.out.println(suspectService.updateSuspect(
                suspectId, name, age, occupation, description));
    }

    private static void deleteSuspect() {
        int suspectId = readNumber("Suspect ID to delete: ");
        System.out.println(suspectService.deleteSuspect(suspectId));
    }

    private static void showClueManagementMenu() {
        while (true) {
            System.out.println("\n===== CLUE MANAGEMENT =====");
            System.out.println("1. Add New Clue");
            System.out.println("2. View Clues by Case");
            System.out.println("3. Mark Key Evidence");
            System.out.println("4. Back to Case Management");

            int choice = readNumber("Enter your choice: ");
            switch (choice) {
                case 1 -> addClue();
                case 2 -> viewClues();
                case 3 -> markKeyEvidence();
                case 4 -> { return; }
                default -> System.out.println("Choose one of the listed options.");
            }
        }
    }

    private static void viewClues() {
        int caseId = readActiveCaseId();
        if (caseId <= 0) {
            return;
        }

        printClues(clueService.getCluesByCaseId(caseId));
    }

    private static void showSolutionManagementMenu(User currentUser) {
        if (currentUser == null) {
            System.out.println("Log in before submitting or viewing solutions.");
            return;
        }

        while (true) {
            System.out.println("\n===== SOLUTION MANAGEMENT =====");
            System.out.println("1. Submit Solution");
            System.out.println("2. View Submitted Solutions");
            System.out.println("3. Back to Case Management");

            int choice = readNumber("Enter your choice: ");
            switch (choice) {
                case 1 -> submitCaseSolution();
                case 2 -> viewSubmittedSolutions();
                case 3 -> { return; }
                default -> System.out.println("Choose one of the listed options.");
            }
        }
    }

    private static void submitCaseSolution() {
        int caseId = readActiveCaseId();
        if (caseId <= 0) {
            return;
        }

        Case selectedCase = caseService.getCaseById(caseId);
        showCaseDetails(selectedCase, false);
        List<Clue> availableClues = clueService.getCluesByCaseId(caseId)
                .stream()
                .filter(clue -> !clue.isHidden())
                .toList();
        playCase(caseId, availableClues);
    }

    private static void viewSubmittedSolutions() {
        int caseId = readActiveCaseId();
        if (caseId <= 0) {
            return;
        }

        List<Solution> solutions = solutionService.getSolutionsByCaseId(caseId);
        if (solutions.isEmpty()) {
            System.out.println("No submitted solutions found for this case.");
            return;
        }

        printSectionHeading("SUBMITTED SOLUTIONS");
        for (Solution solution : solutions) {
            System.out.println("Solution ID : " + solution.getSolutionId());
            System.out.println("Detective ID: " + solution.getUserId());
            System.out.println("Answer      : " + solution.getSubmittedAnswer());
            System.out.println("Result      : "
                    + (solution.isCorrect() ? "Correct" : "Incorrect"));
            System.out.println("Submitted   : " + solution.getSubmittedAt());
            System.out.println("----------------------------------------");
        }
    }

    private static void createCase() {
        String title = readLine("Title: ");
        String description = readLine("Description: ");
        String category = readLine("Category (for example, theft or fraud): ");
        String difficulty = readLine("Difficulty (Easy/Medium/Hard): ");
        String answer = readLine("Correct suspect name (private): ");

        String result = caseService.createCase(
                title, description, difficulty, answer,
                category, currentUserId);
        System.out.println(result);
    }

    private static void addSuspect() {
        int caseId = readActiveCaseId();
        if (caseId <= 0) {
            return;
        }
        String name = readLine("Name: ");
        int age = readNumber("Age: ");
        String occupation = readLine("Occupation: ");
        String description = readLine("Description: ");
        boolean isGuilty = readYesNo("Is this suspect responsible? (y/n): ");

        System.out.println(suspectService.addSuspect(
                caseId, name, age, occupation, description, isGuilty));
    }

    private static void addClue() {
        int caseId = readActiveCaseId();
        if (caseId <= 0) {
            return;
        }
        String title = readLine("Clue title: ");
        String description = readLine("Description: ");
        boolean isHidden = readYesNo("Keep this clue hidden from detectives? (y/n): ");

        System.out.println(clueService.addClue(
                caseId, title, description, isHidden));
    }

    private static void markKeyEvidence() {
        int clueId = readNumber("Clue ID: ");
        boolean updated = evaluationService.markKeyEvidence(clueId, true);

        System.out.println(updated
                ? "Marked as key evidence."
                : "Clue not found or update failed.");
    }

    /** Displays the active cases and converts a display number to its database ID. */
    private static int readActiveCaseId() {
        List<Case> activeCases = caseService.getAllCases();
        if (activeCases.isEmpty()) {
            System.out.println("No active cases are available.");
            return -1;
        }

        printCases(activeCases);
        int caseNumber = readNumber("Case number: ");
        if (caseNumber < 1 || caseNumber > activeCases.size()) {
            System.out.println("That case number is not in the list.");
            return -1;
        }

        return activeCases.get(caseNumber - 1).getCaseId();
    }

    private static void printRows(List<String> rows) {
        if (rows.isEmpty()) {
            System.out.println("No records yet.");
            return;
        }

        for (String row : rows) {
            System.out.println(row);
        }
    }

    private static void printLeaderboard() {
        List<String> leaderboardRows = evaluationService.getLeaderboard();

        if (leaderboardRows.isEmpty()) {
            System.out.println("No leaderboard results yet.");
            return;
        }

        if (!leaderboardRows.get(0).contains("|")) {
            printRows(leaderboardRows);
            return;
        }

        printSectionHeading("DETECTIVE LEADERBOARD");
        System.out.println("Points show each detective's best score for each case.");
        System.out.println();
        System.out.printf("%-6s | %-25s | %-19s | %-9s | %-12s%n",
                "RANK", "DETECTIVE", "BEST-CASE POINTS", "ATTEMPTS", "CASES SOLVED");
        System.out.println("-------+---------------------------+---------------------+-----------+-------------");

        for (int index = 0; index < leaderboardRows.size(); index++) {
            String[] columns = leaderboardRows.get(index).split("\\s*\\|\\s*");

            if (columns.length != 4) {
                System.out.println(leaderboardRows.get(index));
                continue;
            }

            System.out.printf("%-6d | %-25s | %-19s | %-9s | %-12s%n",
                    index + 1,
                    columns[0],
                    getMetricValue(columns[1], "best-case points "),
                    getMetricValue(columns[2], "attempts "),
                    getMetricValue(columns[3], "cases solved "));
        }
    }

    private static String getMetricValue(String column, String label) {
        if (column.startsWith(label)) {
            return column.substring(label.length());
        }
        return column;
    }

    private static void printSectionHeading(String heading) {
        System.out.println();
        System.out.println("========================================");
        System.out.println("  " + heading);
        System.out.println("========================================");
    }

    private static int readNumber(String prompt) {
        while (true) {
            try {
                return Integer.parseInt(readLine(prompt).trim());
            } catch (NumberFormatException e) {
                System.out.println("Enter a whole number.");
            }
        }
    }

    private static String readLine(String prompt) {
        System.out.print(prompt);
        return scanner.nextLine();
    }

    private static boolean readYesNo(String prompt) {
        return readLine(prompt).trim().equalsIgnoreCase("y");
    }
}
