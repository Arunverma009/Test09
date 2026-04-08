import { LightningElement, track } from 'lwc';

const QUIZ_DATA = [
    { id: 1, question1: "What is the purpose of a Salesforce sandbox?", options: [
        { label: "For production use", value: "prod" },
        { label: "For development and testing", value: "For development and testing" },
        { label: "For backups", value: "backup" },
        { label: "For marketing only", value: "mkt" }
    ], correctAnswer: "For development and testing" },
    { id: 2, question1: "Which Salesforce automation tool allows record-triggered flows?", options: [
        { label: "Workflow Rules", value: "workflow" }, 
        { label: "Process Builder", value: "pb" }, 
        { label: "Flow Builder", value: "Flow Builder" }, 
        { label: "Apex Triggers", value: "apex" }
    ], correctAnswer: "Flow Builder" }, 
    { id: 3, question1: "What is the relationship type between Account and Contact?", options: [
        { label: "Master-Detail", value: "md" },
        { label: "Lookup", value: "Lookup" },
        { label: "Many-to-Many", value: "mm" },
        { label: "Junction", value: "junction" }
    ], correctAnswer: "Lookup" },
    { id: 4, question1: "Which field type can be used as an external ID?", options: [
        { label: "Number", value: "number" },
        { label: "Text", value: "text" },
        { label: "Email", value: "email" },
        { label: "All of the above", value: "All of the above" }
    ], correctAnswer: "All of the above" },
    { id: 5, question1: "Which API is used for metadata deployment?", options: [
        { label: "REST API", value: "REST API" },
        { label: "Metadata API", value: "Metadata API" },
        { label: "Bulk API", value: "bulk" },
        { label: "Streaming API", value: "stream" }
    ], correctAnswer: "Metadata API" },
    { id: 6, question1: "What does a junction object do?", options: [
        { label: "Connects two objects in many-to-many", value: "Connects two objects in many-to-many" },
        { label: "Holds automation", value: "auto" },
        { label: "Stores reports", value: "rep" },
        { label: "None", value: "none" }
    ], correctAnswer: "Connects two objects in many-to-many" },
    { id: 7, question1: "What is the default record access for a new org?", options: [
        { label: "Public Read/Write", value: "rw" },
        { label: "Private", value: "Private" },
        { label: "Public Read Only", value: "ro" },
        { label: "Controlled by Parent", value: "parent" }
    ], correctAnswer: "Private" },
    { id: 8, question1: "What is the governor limit for SOQL queries per transaction?", options: [
        { label: "100", value: "100" },
        { label: "150", value: "150" },
        { label: "200", value: "200" },
        { label: "250", value: "250" }
    ], correctAnswer: "100" },
    { id: 9, question1: "Which object stores user login info?", options: [
        { label: "LoginHistory", value: "LoginHistory" },
        { label: "UserInfo", value: "user" },
        { label: "SetupAuditTrail", value: "setup" },
        { label: "Session", value: "session" }
    ], correctAnswer: "LoginHistory" },
    { id: 10, question1: "What’s the data storage limit for Enterprise Edition?", options: [
        { label: "10 GB + 20 MB/user", value: "10 GB + 20 MB/user" },
        { label: "20 GB", value: "20" },
        { label: "5 GB", value: "5" },
        { label: "Unlimited", value: "unlim" }
    ], correctAnswer: "10 GB + 20 MB/user" },
    { id: 11, question1: "Which field type cannot be used in formula fields?", options: [
        { label: "Text", value: "text" },
        { label: "Encrypted Text", value: "Encrypted Text" },
        { label: "Number", value: "num" },
        { label: "Date", value: "date" }
    ], correctAnswer: "Encrypted Text" },
    { id: 12, question1: "Which of these can trigger a Flow?", options: [
        { label: "Record creation/update", value: "rec" },
        { label: "Button click", value: "btn" },
        { label: "Schedule", value: "sched" },
        { label: "All of the above", value: "All of the above" }
    ], correctAnswer: "All of the above" },
    { id: 13, question1: "What is a permission set used for?", options: [
        { label: "Restrict access", value: "restrict" },
        { label: "Extend access", value: "Extend access" },
        { label: "Replace profiles", value: "replace" },
        { label: "Create records", value: "create" }
    ], correctAnswer: "Extend access" },
    { id: 14, question1: "What’s the max batch size for Data Loader?", options: [
        { label: "1,000", value: "1k" },
        { label: "5,000", value: "5k" },
        { label: "10,000", value: "10k" },
        { label: "20,000", value: "20k" }
    ], correctAnswer: "10k" },
    { id: 15, question1: "Which of the following can you deploy with Change Sets?", options: [
        { label: "Profiles", value: "prof" },
        { label: "Apex Classes", value: "apex" },
        { label: "Objects", value: "obj" },
        { label: "All of the above", value: "All of the above" }
    ], correctAnswer: "All of the above" },
    { id: 16, question1: "Which tool is used for data migration?", options: [
        { label: "Data Loader", value: "dl" },
        { label: "Workbench", value: "wb" },
        { label: "Dataloader.io", value: "dio" },
        { label: "All of the above", value: "All of the above" }
    ], correctAnswer: "All of the above" },
    { id: 17, question1: "Which Salesforce object stores email templates?", options: [
        { label: "EmailTemplate", value: "EmailTemplate" },
        { label: "Document", value: "doc" },
        { label: "StaticResource", value: "sr" },
        { label: "ContentVersion", value: "cv" }
    ], correctAnswer: "EmailTemplate" },
    { id: 18, question1: "Which of the following is not a valid relationship?", options: [
        { label: "Lookup", value: "lookup" },
        { label: "Master-Detail", value: "md" },
        { label: "External", value: "External" },
        { label: "Self", value: "self" }
    ], correctAnswer: "External" },
    { id: 19, question1: "Which object stores user info?", options: [
        { label: "User", value: "User" },
        { label: "LoginHistory", value: "login" },
        { label: "SetupEntityAccess", value: "setup" },
        { label: "PermissionSet", value: "perm" }
    ], correctAnswer: "User" },
    { id: 20, question1: "What is the purpose of a record type?", options: [
        { label: "To define business processes", value: "bp" },
        { label: "To create new users", value: "user" },
        { label: "To store API calls", value: "api" },
        { label: "To manage validation rules", value: "val" }
    ], correctAnswer: "To define business processes" }
];

export default class QuizApp extends LightningElement {
    cardTitle = 'Salesforce Quiz';
    cardIcon = 'standard:task';

    @track questions = QUIZ_DATA.map((q, index) => ({
        ...q,
        displayNumber: index + 1,
        isAnswered: false,
        isCorrect: false,
        selectedValue: null
    }));

    @track currentPage = 1;
    questionsPerPage = 7;

    handleOptionChange(event) {
        const selectedValue = event.detail.value;
        const questionId = parseInt(event.target.name, 10);

        const questionIndex = this.questions.findIndex(q => q.id === questionId);
        if (questionIndex !== -1) {
            const question = { ...this.questions[questionIndex] };
            if (!question.isAnswered) {
                question.selectedValue = selectedValue;
                question.isAnswered = true;
                question.isCorrect = question.correctAnswer === selectedValue;

                this.questions = [
                    ...this.questions.slice(0, questionIndex),
                    question,
                    ...this.questions.slice(questionIndex + 1)
                ];
            }
        }
    }

    handleNext() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
        }
    }

    handlePrevious() {
        if (this.currentPage > 1) {
            this.currentPage--;
        }
    }

    get totalQuestions() {
        return this.questions.length;
    }

    get answeredCount() {
        return this.questions.filter(q => q.isAnswered).length;
    }

    get score() {
        return this.questions.filter(q => q.isCorrect).length;
    }

    get progressValue() {
        return (this.answeredCount / this.totalQuestions) * 100;
    }

    get totalPages() {
        return Math.ceil(this.totalQuestions / this.questionsPerPage);
    }

    get paginatedQuestions() {
        const start = (this.currentPage - 1) * this.questionsPerPage;
        const end = start + this.questionsPerPage;
        return this.questions.slice(start, end);
    }

    get isFirstPage() {
        return this.currentPage === 1;
    }

    get isLastPage() {
        return this.currentPage === this.totalPages;
    }

    get isQuizCompleted() {
        return this.answeredCount === this.totalQuestions;
    }
}