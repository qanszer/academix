-- DATABASE SET UP for Academix
-- Launch XAMPP > Start Apache and MySQL > launch browser > open "http://localhost/phpmyadmin/" >>>
-- >>> on the left tab, at the top, click "New" or if existing already, click "academix_db" >>>
-- >>> click "Import" at the upper tabs > proceed to import this file you are reading "academix_db.sql"
-- -- -- Brandon

-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 26, 2026 at 07:50 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `academix_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `document_categories`
--

CREATE TABLE `document_categories` (
  `category_id` int(10) UNSIGNED NOT NULL,
  `category_name` varchar(150) NOT NULL,
  `tab_label` varchar(80) NOT NULL,
  `sort_order` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `document_categories`
--

INSERT INTO `document_categories` (`category_id`, `category_name`, `tab_label`, `sort_order`) VALUES
(1, 'Document', 'Document', 1),
(2, 'Transfer Credential Package', 'Transfer', 2),
(3, 'Transcript of Records', 'Transcripts', 3),
(4, 'Certificates', 'Certificates', 4),
(5, 'Authentication / CAV / Apostille', 'Authentication', 5),
(6, 'For CHED Only', 'CHED only', 6),
(7, 'Certified True Copy of the Original Records', 'Certified copies', 7),
(8, 'Others', 'Others', 8);

-- --------------------------------------------------------

--
-- Table structure for table `document_requests`
--

CREATE TABLE `document_requests` (
  `request_id` int(10) UNSIGNED NOT NULL,
  `student_user_id` int(10) UNSIGNED NOT NULL,
  `document_type_id` int(10) UNSIGNED NOT NULL,
  `assigned_staff_user_id` int(10) UNSIGNED DEFAULT NULL,
  `request_status` enum('Pending','Processing','Ready','Completed','Rejected') NOT NULL,
  `purpose` text DEFAULT NULL,
  `quantity` int(10) UNSIGNED DEFAULT 1 CHECK (`quantity` > 0),
  `submitted_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `completed_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `document_requests`
--

INSERT INTO `document_requests` (`request_id`, `student_user_id`, `document_type_id`, `assigned_staff_user_id`, `request_status`, `purpose`, `quantity`, `submitted_at`, `updated_at`, `completed_at`) VALUES
(1, 6, 5, 2, 'Processing', 'Employment application requirement', 2, '2026-11-01 20:20:04', '2026-11-03 20:20:04', NULL),
(2, 3, 20, 2, 'Ready', 'Scholarship grant submission', 1, '2026-10-30 20:20:04', '2026-11-02 20:20:04', NULL),
(3, 4, 1, 2, 'Rejected', 'Personal evaluation and record check', 1, '2026-11-04 20:20:04', '2026-11-26 10:13:09', NULL),
(4, 5, 3, 2, 'Completed', 'Board exam application requirement', 1, '2026-10-28 20:21:36', '2026-10-31 20:21:36', '2026-10-31 20:21:36'),
(5, 3, 1, NULL, 'Pending', 'qwe', 1, '2026-11-26 10:13:23', '2026-11-26 10:13:23', NULL),
(6, 3, 1, NULL, 'Pending', 'qwe', 1, '2026-11-26 10:13:26', '2026-11-26 10:13:26', NULL),
(7, 3, 1, NULL, 'Pending', 'qwe', 1, '2026-11-26 10:13:27', '2026-11-26 10:13:27', NULL),
(8, 3, 1, NULL, 'Pending', 'qwe', 1, '2026-11-26 10:13:28', '2026-11-26 10:13:28', NULL),
(9, 3, 1, 2, 'Rejected', 'qwe', 1, '2026-11-26 10:13:28', '2026-11-26 12:59:38', NULL),
(10, 6, 1, 2, 'Completed', 'test request', 1, '2026-11-26 11:55:28', '2026-11-26 12:18:07', '2026-11-26 05:18:07'),
(11, 6, 39, 2, 'Rejected', 'test request 1', 1, '2026-11-26 12:24:22', '2026-11-26 12:25:55', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `document_types`
--

CREATE TABLE `document_types` (
  `document_type_id` int(10) UNSIGNED NOT NULL,
  `category_id` int(10) UNSIGNED DEFAULT NULL,
  `document_name` varchar(150) NOT NULL,
  `card_name` varchar(150) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `hint` varchar(255) NOT NULL DEFAULT '',
  `keywords` text DEFAULT NULL,
  `turnaround` varchar(80) DEFAULT NULL,
  `unit` varchar(20) NOT NULL DEFAULT 'copy',
  `is_free_text` tinyint(1) NOT NULL DEFAULT 0,
  `fee` decimal(10,2) DEFAULT 0.00 CHECK (`fee` >= 0.00),
  `is_active` tinyint(1) NOT NULL,
  `sort_order` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `document_types`
--

INSERT INTO `document_types` (`document_type_id`, `category_id`, `document_name`, `card_name`, `description`, `hint`, `keywords`, `turnaround`, `unit`, `is_free_text`, `fee`, `is_active`, `sort_order`, `created_at`) VALUES
(1, 1, 'True Copy of Grades', 'True Copy of Grades', 'A copy of your grades, certified as a true copy by the Registrar.', '', 'tcg grades', '1 working day', 'copy', 0, 100.00, 1, 1, '2026-11-04 20:04:39'),
(2, 1, 'AESAR (Automated Evaluation of Students Academic Records)', 'AESAR', 'An automated summary of your academic standing and the subjects you still need to complete.', 'Automated Evaluation of Students Academic Records', 'aesar evaluation standing', '3 working days', 'copy', 0, 150.00, 1, 2, '2026-11-04 20:04:39'),
(3, 2, 'Transfer Credential Package (Honorable Dismissal) Undergraduate', 'Transfer Credential Package (Honorable Dismissal) Undergraduate', 'Everything a receiving school asks for when you transfer, issued together as one set.', 'Bundle of 3 documents', 'transfer honorable dismissal package bundle', '5 working days', 'set', 0, 400.00, 1, 3, '2026-11-04 20:04:39'),
(4, 3, 'Transcript of Records - For Abroad OTR (Undergraduate)', 'For Abroad OTR (Undergraduate)', 'Official transcript for study or work outside the Philippines.', '', 'transcript tor otr abroad overseas foreign', '7 working days', 'copy', 0, 350.00, 1, 4, '2026-11-04 20:04:39'),
(5, 3, 'Transcript of Records - For Employment OTR (Undergraduate)', 'For Employment OTR (Undergraduate)', 'Official transcript to submit to an employer.', '', 'transcript tor otr employment job work', '5 working days', 'copy', 0, 300.00, 1, 5, '2026-11-04 20:04:39'),
(6, 3, 'Transcript of Records - For Evaluation', 'For Evaluation', 'Transcript for evaluation by another school or office.', '', 'transcript tor otr evaluation', '5 working days', 'copy', 0, 300.00, 1, 6, '2026-11-04 20:04:39'),
(7, 3, 'Transcript of Records - For Evaluation (Application for Bachelor of Laws Entrance Exam)', 'For Evaluation (Application for Bachelor of Laws Entrance Exam)', 'Transcript for the Bachelor of Laws entrance exam application.', '', 'transcript tor otr law llb entrance exam', '5 working days', 'copy', 0, 320.00, 1, 7, '2026-11-04 20:04:39'),
(8, 3, 'Transcript of Records - For Evaluation (Application for Graduate Studies)', 'For Evaluation (Application for Graduate Studies)', 'Transcript for a graduate school application.', '', 'transcript tor otr graduate masters doctorate', '5 working days', 'copy', 0, 320.00, 1, 8, '2026-11-04 20:04:39'),
(9, 3, 'Transcript of Records - For International Evaluation', 'For International Evaluation', 'Transcript sent to an international credential evaluation agency.', '', 'transcript tor otr international foreign credential wes', '10 working days', 'copy', 0, 450.00, 1, 9, '2026-11-04 20:04:39'),
(10, 3, 'Transcript of Records - For OJT', 'For OJT', 'Transcript for on-the-job training or internship placement.', '', 'transcript tor otr ojt internship practicum', '3 working days', 'copy', 0, 200.00, 1, 10, '2026-11-04 20:04:39'),
(11, 3, 'Transcript of Records - For Professional Regulations Commission (PRC - Undergraduate)', 'For Professional Regulations Commission (PRC - Undergraduate)', 'Transcript for a PRC licensure exam application.', '', 'transcript tor otr prc board exam licensure', '5 working days', 'copy', 0, 300.00, 1, 11, '2026-11-04 20:04:39'),
(12, 3, 'Transcript of Records - For Scholarship Application', 'For Scholarship Application', 'Transcript to submit with a scholarship application.', '', 'transcript tor otr scholarship grant', '3 working days', 'copy', 0, 150.00, 1, 12, '2026-11-04 20:04:39'),
(13, 4, 'Certificate of Class Ranking (Undergraduate)', 'Certificate of Class Ranking (Undergraduate)', 'States your rank within your graduating class or program.', '', 'rank honors', '3 working days', 'copy', 0, 120.00, 1, 13, '2026-11-04 20:04:39'),
(14, 4, 'Certificate of Clock Hours (Undergraduate)', 'Certificate of Clock Hours (Undergraduate)', 'Lists the contact hours of the subjects you took.', '', 'hours', '3 working days', 'copy', 0, 100.00, 1, 14, '2026-11-04 20:04:39'),
(15, 4, 'Certificate of Correction of Name/Birth Date/Place of Birth', 'Certificate of Correction of Name/Birth Date/Place of Birth', 'Confirms a corrected entry in your school records.', '', 'correction amend', '7 working days', 'copy', 0, 250.00, 1, 15, '2026-11-04 20:04:39'),
(16, 4, 'Certificate of Eligibility (C1) for Law Students', 'Certificate of Eligibility (C1) for Law Students', 'Confirms you meet the requirements to enter law school.', '', 'law c1 eligibility', '5 working days', 'copy', 0, 150.00, 1, 16, '2026-11-04 20:04:39'),
(17, 4, 'Certificate of English Course Taken', 'Certificate of English Course Taken', 'Lists the English courses you completed.', '', 'english', '3 working days', 'copy', 0, 100.00, 1, 17, '2026-11-04 20:04:39'),
(18, 4, 'Certificate of Equivalency (UAE)', 'Certificate of Equivalency (UAE)', 'States the equivalency of your program for use in the UAE.', '', 'uae emirates equivalency abroad', '7 working days', 'copy', 0, 300.00, 1, 18, '2026-11-04 20:04:39'),
(19, 4, 'Certificate of General Weighted Average (Undergraduate)', 'Certificate of General Weighted Average (Undergraduate)', 'States your general weighted average.', '', 'gwa gpa average', '2 working days', 'copy', 0, 100.00, 1, 19, '2026-11-04 20:04:39'),
(20, 4, 'Certificate of Good Moral Character', 'Certificate of Good Moral Character', 'States that you have no record of a disciplinary offense.', '', 'gmc good moral conduct', '2 working days', 'copy', 0, 150.00, 1, 20, '2026-11-04 20:04:39'),
(21, 4, 'Certificate of Grading System', 'Certificate of Grading System', 'Explains the grading scale the university uses.', '', 'grading scale', '2 working days', 'copy', 0, 80.00, 1, 21, '2026-11-04 20:04:39'),
(22, 4, 'Certificate of Medium of Instruction', 'Certificate of Medium of Instruction', 'States the language your courses were taught in.', '', 'moi language english', '3 working days', 'copy', 0, 100.00, 1, 22, '2026-11-04 20:04:39'),
(23, 4, 'Certificate of Medium of Instruction (with Percentage)', 'Certificate of Medium of Instruction (with Percentage)', 'Like the standard certificate, with the share of courses taught in each language.', '', 'moi language percentage', '3 working days', 'copy', 0, 130.00, 1, 23, '2026-11-04 20:04:39'),
(24, 4, 'Certificate of NSTP Serial Number', 'Certificate of NSTP Serial Number', 'States the serial number of your NSTP completion.', '', 'nstp rotc cwts lts serial', '2 working days', 'copy', 0, 80.00, 1, 24, '2026-11-04 20:04:39'),
(25, 4, 'Certificate of Student Status', 'Certificate of Student Status', 'States whether you are currently enrolled and in what program.', '', 'enrolled regular status', '1 working day', 'copy', 0, 100.00, 1, 25, '2026-11-04 20:04:39'),
(26, 4, 'Certificate of Translation to English for Filipino Students', 'Certificate of Translation to English for Filipino Students', 'English translation of a record issued in Filipino.', '', 'translation filipino english', '5 working days', 'copy', 0, 150.00, 1, 26, '2026-11-04 20:04:39'),
(27, 4, 'Certificate of Units Earned (Undergraduate)', 'Certificate of Units Earned (Undergraduate)', 'States how many units you have completed so far.', '', 'units credits', '2 working days', 'copy', 0, 100.00, 1, 27, '2026-11-04 20:04:39'),
(28, 4, 'Course Descriptions (Undergraduate)', 'Course Descriptions (Undergraduate)', 'Official descriptions of the courses in your program.', '', 'syllabus curriculum subjects', '7 working days', 'copy', 0, 250.00, 1, 28, '2026-11-04 20:04:39'),
(29, 4, 'Related Learning Experiences (RLE - Undergraduate)', 'Related Learning Experiences (RLE - Undergraduate)', 'Records the hours and areas of your related learning experience.', '', 'rle nursing clinical', '5 working days', 'copy', 0, 150.00, 1, 29, '2026-11-04 20:04:39'),
(30, 5, 'Authentication - For Abroad - Undergraduate', 'For Abroad - Undergraduate', 'Authentication or apostille of your records for use abroad.', '', 'cav apostille abroad authenticate', '10 working days', 'copy', 0, 500.00, 1, 30, '2026-11-04 20:04:39'),
(31, 5, 'Authentication - Certificate of Enrollment', 'Certificate of Enrollment', 'Authenticated certificate of enrollment.', '', 'cav apostille authenticate', '5 working days', 'copy', 0, 200.00, 1, 31, '2026-11-04 20:04:39'),
(32, 5, 'Authentication - Certified Copy of Transcript of Records', 'Certified Copy of Transcript of Records', 'Certified copy of your transcript, ready for authentication.', '', 'cav apostille authenticate transcript tor', '7 working days', 'copy', 0, 350.00, 1, 32, '2026-11-04 20:04:39'),
(33, 5, 'Authentication - CHED Endorsement', 'CHED Endorsement', 'School endorsement to submit for CHED authentication.', '', 'cav apostille authenticate ched', '7 working days', 'copy', 0, 250.00, 1, 33, '2026-11-04 20:04:39'),
(34, 6, 'For CHED - Certificate of Enrollment', 'Certificate of Enrollment', 'Certificate of enrollment issued for CHED use only.', '', '', '3 working days', 'copy', 0, 100.00, 1, 34, '2026-11-04 20:04:39'),
(35, 6, 'For CHED - CHED Endorsement', 'CHED Endorsement', 'Endorsement of your records to CHED. No fee when issued to CHED.', '', '', '5 working days', 'copy', 0, 0.00, 1, 35, '2026-11-04 20:04:39'),
(36, 6, 'For CHED - Transcript of Records', 'Transcript of Records', 'Transcript of records issued for CHED use only.', '', 'tor otr', '5 working days', 'copy', 0, 300.00, 1, 36, '2026-11-04 20:04:39'),
(37, 7, 'Academic Calendar (Certified True Copy)', 'Academic Calendar', 'Certified copy of the academic calendar for your school year.', '', '', '1 working day', 'copy', 0, 50.00, 1, 37, '2026-11-04 20:04:39'),
(38, 7, 'Certificate of Registration (Certified True Copy)', 'Certificate of Registration', 'Certified copy of your registration for a given term.', '', 'cor registration', '1 working day', 'copy', 0, 80.00, 1, 38, '2026-11-04 20:04:39'),
(39, 7, 'Computerized Grades (Certified True Copy)', 'Computerized Grades', 'Certified copy of your grades as printed from the system.', '', '', '2 working days', 'copy', 0, 100.00, 1, 39, '2026-11-04 20:04:39'),
(40, 8, 'Others', 'Others', 'Not in the list? Describe what you need and the Registrar will confirm the fee.', 'Not in the list? Describe what you need.', 'other not listed custom', 'Varies by document', 'copy', 1, 0.00, 1, 40, '2026-11-04 20:04:39');

-- --------------------------------------------------------

--
-- Table structure for table `document_type_inclusions`
--

CREATE TABLE `document_type_inclusions` (
  `document_type_id` int(10) UNSIGNED NOT NULL,
  `included_document_name` varchar(180) NOT NULL,
  `sort_order` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `document_type_inclusions`
--

INSERT INTO `document_type_inclusions` (`document_type_id`, `included_document_name`, `sort_order`) VALUES
(3, 'Certificate of Good Moral Character', 1),
(3, 'Transfer Credential Certificate (Honorable Dismissal)', 2),
(3, 'True Copy of Grades', 3);

-- --------------------------------------------------------

--
-- Table structure for table `document_type_requirements`
--

CREATE TABLE `document_type_requirements` (
  `requirement_id` int(10) UNSIGNED NOT NULL,
  `document_type_id` int(10) UNSIGNED NOT NULL,
  `requirement_label` varchar(180) NOT NULL,
  `instruction` varchar(255) NOT NULL DEFAULT '',
  `is_upload` tinyint(1) NOT NULL DEFAULT 0,
  `sort_order` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `document_type_requirements`
--

INSERT INTO `document_type_requirements` (`requirement_id`, `document_type_id`, `requirement_label`, `instruction`, `is_upload`, `sort_order`) VALUES
(1, 1, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(2, 1, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(3, 2, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(4, 2, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(5, 3, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 1),
(6, 3, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(7, 3, 'Original clearance form', 'Submit in person at the Registrar', 0, 3),
(8, 3, 'No outstanding balance', 'Checked by the Cashier', 0, 4),
(9, 4, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 1),
(10, 4, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(11, 4, 'Admission or visa letter', 'Upload as PDF, JPG or PNG', 1, 3),
(12, 4, 'Original clearance form', 'Submit in person at the Registrar', 0, 4),
(13, 5, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 1),
(14, 5, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(15, 5, 'Original clearance form', 'Submit in person at the Registrar', 0, 3),
(16, 6, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 1),
(17, 6, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(18, 6, 'Original clearance form', 'Submit in person at the Registrar', 0, 3),
(19, 7, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 1),
(20, 7, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(21, 7, 'Law entrance exam application form', 'Upload as PDF, JPG or PNG', 1, 3),
(22, 7, 'Original clearance form', 'Submit in person at the Registrar', 0, 4),
(23, 8, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 1),
(24, 8, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(25, 8, 'Graduate school application form', 'Upload as PDF, JPG or PNG', 1, 3),
(26, 8, 'Original clearance form', 'Submit in person at the Registrar', 0, 4),
(27, 9, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 1),
(28, 9, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(29, 9, 'Evaluating agency request form', 'Upload as PDF, JPG or PNG', 1, 3),
(30, 9, 'Original clearance form', 'Submit in person at the Registrar', 0, 4),
(31, 10, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 1),
(32, 10, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(33, 10, 'OJT endorsement letter', 'Upload as PDF, JPG or PNG', 1, 3),
(34, 10, 'Original clearance form', 'Submit in person at the Registrar', 0, 4),
(35, 11, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 1),
(36, 11, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(37, 11, 'PRC application reference', 'Upload as PDF, JPG or PNG', 1, 3),
(38, 11, 'Original clearance form', 'Submit in person at the Registrar', 0, 4),
(39, 12, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 1),
(40, 12, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(41, 12, 'Scholarship notice or grant letter', 'Upload as PDF, JPG or PNG', 1, 3),
(42, 12, 'Original clearance form', 'Submit in person at the Registrar', 0, 4),
(43, 13, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(44, 13, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(45, 14, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(46, 14, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(47, 15, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 1),
(48, 15, 'PSA birth certificate', 'Upload as PDF, JPG or PNG', 1, 2),
(49, 15, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 3),
(50, 15, 'No outstanding balance', 'Checked by the Cashier', 0, 4),
(51, 16, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 1),
(52, 16, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 2),
(53, 16, 'No outstanding balance', 'Checked by the Cashier', 0, 3),
(54, 17, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(55, 17, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(56, 18, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 1),
(57, 18, 'Letter from the receiving office', 'Upload as PDF, JPG or PNG', 1, 2),
(58, 18, 'No outstanding balance', 'Checked by the Cashier', 0, 3),
(59, 19, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(60, 19, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(61, 20, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(62, 20, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(63, 21, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(64, 21, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(65, 22, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(66, 22, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(67, 23, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(68, 23, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(69, 24, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(70, 24, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(71, 25, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(72, 25, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(73, 26, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(74, 26, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(75, 27, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(76, 27, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(77, 28, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(78, 28, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(79, 29, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(80, 29, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(81, 30, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 1),
(82, 30, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(83, 30, 'Passport copy', 'Upload as PDF, JPG or PNG', 1, 3),
(84, 30, 'Original clearance form', 'Submit in person at the Registrar', 0, 4),
(85, 30, 'Original documents to authenticate', 'Submit in person at the Registrar', 0, 5),
(86, 31, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 1),
(87, 31, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(88, 31, 'Original clearance form', 'Submit in person at the Registrar', 0, 3),
(89, 32, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 1),
(90, 32, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(91, 32, 'Original clearance form', 'Submit in person at the Registrar', 0, 3),
(92, 33, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 1),
(93, 33, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(94, 33, 'Original clearance form', 'Submit in person at the Registrar', 0, 3),
(95, 34, 'CHED request form', 'Upload as PDF, JPG or PNG', 1, 1),
(96, 34, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(97, 34, 'No outstanding balance', 'Checked by the Cashier', 0, 3),
(98, 35, 'CHED request form', 'Upload as PDF, JPG or PNG', 1, 1),
(99, 35, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(100, 36, 'Request letter', 'Upload as PDF, JPG or PNG', 1, 1),
(101, 36, 'Valid ID', 'Upload as PDF, JPG or PNG', 1, 2),
(102, 36, 'CHED request form', 'Upload as PDF, JPG or PNG', 1, 3),
(103, 36, 'Original clearance form', 'Submit in person at the Registrar', 0, 4),
(104, 37, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(105, 37, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(106, 38, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(107, 38, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(108, 39, 'Valid school ID', 'Show it when you pick up the document', 0, 1),
(109, 39, 'No outstanding balance', 'Checked by the Cashier', 0, 2),
(110, 40, 'Description of the document', 'Describe it in the Details section', 0, 1),
(111, 40, 'Valid school ID', 'Show it when you pick up the document', 0, 2);

-- --------------------------------------------------------

--
-- Table structure for table `messages`
--

CREATE TABLE `messages` (
  `message_id` int(10) UNSIGNED NOT NULL,
  `request_id` int(10) UNSIGNED NOT NULL,
  `sender_user_id` int(10) UNSIGNED NOT NULL,
  `message_body` text NOT NULL,
  `sent_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `messages`
--

INSERT INTO `messages` (`message_id`, `request_id`, `sender_user_id`, `message_body`, `sent_at`) VALUES
(1, 1, 6, 'Good day po, should I submit the hard copy of my clearance form now?', '2026-11-02 20:20:04'),
(2, 1, 2, 'Hello Brandon, yes please drop it off at window 3 during working hours.', '2026-11-03 20:20:04'),
(3, 2, 3, 'Is my good moral certificate ready for release?', '2026-11-01 20:20:04'),
(4, 2, 2, 'Yes Eldric, it is already marked ready for pickup at the Registrar counter.', '2026-11-02 20:20:04'),
(5, 4, 5, 'Hello po, I already settled my payment at the cashier.', '2026-10-29 20:21:36'),
(6, 4, 2, 'Got it John Steven, processing your true copy of grades now.', '2026-10-30 20:21:36'),
(7, 1, 2, 'chat test 1 send and read', '2026-11-26 11:49:39'),
(8, 10, 2, 'test reply', '2026-11-26 11:56:17'),
(9, 10, 2, 'test reply 1', '2026-11-26 12:04:48'),
(10, 10, 6, 'test reply 1 to eployee', '2026-11-26 12:09:29'),
(11, 10, 6, 'test reply 2 to employee', '2026-11-26 12:10:02'),
(12, 11, 2, 'for what? - test request 1', '2026-11-26 12:25:07'),
(13, 11, 6, 'im cancelling the request - test request 1', '2026-11-26 12:25:33');

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `notification_id` int(10) UNSIGNED NOT NULL,
  `recipient_user_id` int(10) UNSIGNED NOT NULL,
  `request_id` int(10) UNSIGNED DEFAULT NULL,
  `notification_type` varchar(80) NOT NULL,
  `notification_message` text NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `notifications`
--

INSERT INTO `notifications` (`notification_id`, `recipient_user_id`, `request_id`, `notification_type`, `notification_message`, `is_read`, `created_at`) VALUES
(1, 6, 1, 'STATUS_UPDATE', 'Your request for Transcript of Records is now Processing.', 1, '2026-11-03 20:20:04'),
(2, 3, 2, 'STATUS_UPDATE', 'Your Certificate of Good Moral Character is Ready for Pickup.', 0, '2026-11-02 20:20:04'),
(3, 2, 3, 'NEW_REQUEST', 'New document request received from Gabrielle Angelo Paet.', 0, '2026-11-04 20:20:04'),
(4, 5, 4, 'STATUS_UPDATE', 'Your request for True Copy of Grades has been Completed.', 1, '2026-10-31 20:21:36');

-- --------------------------------------------------------

--
-- Table structure for table `request_status_history`
--

CREATE TABLE `request_status_history` (
  `history_id` int(10) UNSIGNED NOT NULL,
  `request_id` int(10) UNSIGNED NOT NULL,
  `changed_by_user_id` int(10) UNSIGNED DEFAULT NULL,
  `previous_status` enum('Pending','Processing','Ready','Completed','Rejected') DEFAULT NULL,
  `new_status` enum('Pending','Processing','Ready','Completed','Rejected') NOT NULL,
  `change_note` text DEFAULT NULL,
  `changed_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `request_status_history`
--

INSERT INTO `request_status_history` (`history_id`, `request_id`, `changed_by_user_id`, `previous_status`, `new_status`, `change_note`, `changed_at`) VALUES
(1, 1, 3, NULL, 'Pending', 'Request initially submitted by student.', '2026-11-01 20:20:04'),
(2, 1, 2, 'Pending', 'Processing', 'Verified requirements and forwarded to records office.', '2026-11-03 20:20:04'),
(3, 2, 3, NULL, 'Pending', 'Request initially submitted by student.', '2026-10-30 20:20:04'),
(4, 2, 2, 'Pending', 'Processing', 'Checking clearance records.', '2026-11-01 20:20:04'),
(5, 2, 2, 'Processing', 'Ready', 'Document printed and ready for on-site pickup.', '2026-11-02 20:20:04'),
(6, 3, 4, NULL, 'Pending', 'Request submitted.', '2026-11-04 20:20:04'),
(7, 4, 5, NULL, 'Pending', 'Request submitted by student.', '2026-10-28 20:21:36'),
(8, 4, 2, 'Pending', 'Processing', 'Checked records and payment status.', '2026-10-29 20:21:36'),
(9, 4, 2, 'Processing', 'Completed', 'Document picked up and completed.', '2026-10-31 20:21:36'),
(10, 3, 2, 'Pending', 'Processing', 'Status updated by registrar staff.', '2026-11-26 10:13:08'),
(11, 3, 2, 'Processing', 'Rejected', 'Status updated by registrar staff.', '2026-11-26 10:13:09'),
(12, 5, 3, NULL, 'Pending', 'Request submitted by student.', '2026-11-26 10:13:23'),
(13, 6, 3, NULL, 'Pending', 'Request submitted by student.', '2026-11-26 10:13:26'),
(14, 7, 3, NULL, 'Pending', 'Request submitted by student.', '2026-11-26 10:13:27'),
(15, 8, 3, NULL, 'Pending', 'Request submitted by student.', '2026-11-26 10:13:28'),
(16, 9, 3, NULL, 'Pending', 'Request submitted by student.', '2026-11-26 10:13:28'),
(17, 10, 6, NULL, 'Pending', 'Request submitted by student.', '2026-11-26 11:55:28'),
(18, 10, 2, 'Pending', 'Processing', 'Status updated by registrar staff.', '2026-11-26 12:15:41'),
(19, 10, 2, 'Processing', 'Ready', 'Status updated by registrar staff.', '2026-11-26 12:15:51'),
(20, 10, 2, 'Ready', 'Completed', 'Status updated by registrar staff.', '2026-11-26 12:18:07'),
(21, 11, 6, NULL, 'Pending', 'Request submitted by student.', '2026-11-26 12:24:22'),
(22, 11, 2, 'Pending', 'Processing', 'Status updated by registrar staff.', '2026-11-26 12:24:50'),
(23, 11, 2, 'Processing', 'Rejected', 'Status updated by registrar staff.', '2026-11-26 12:25:55'),
(24, 9, 2, 'Pending', 'Rejected', 'Status updated by registrar staff.', '2026-11-26 12:59:38');

-- --------------------------------------------------------

--
-- Table structure for table `roles`
--

CREATE TABLE `roles` (
  `role_id` int(10) UNSIGNED NOT NULL,
  `role_name` varchar(50) NOT NULL,
  `description` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `roles`
--

INSERT INTO `roles` (`role_id`, `role_name`, `description`) VALUES
(1, 'student', 'Enrolled student account'),
(2, 'staff', 'Registrar office personnel'),
(3, 'admin', 'System administrator');

-- --------------------------------------------------------

--
-- Table structure for table `staff_profiles`
--

CREATE TABLE `staff_profiles` (
  `user_id` int(10) UNSIGNED NOT NULL,
  `office` varchar(100) DEFAULT NULL,
  `position` varchar(100) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `staff_profiles`
--

INSERT INTO `staff_profiles` (`user_id`, `office`, `position`, `created_at`, `updated_at`) VALUES
(2, NULL, NULL, '2026-11-26 11:36:44', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `student_profiles`
--

CREATE TABLE `student_profiles` (
  `user_id` int(10) UNSIGNED NOT NULL,
  `program` varchar(150) DEFAULT NULL,
  `year_level` varchar(50) DEFAULT NULL,
  `enrollment_status` varchar(50) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `student_profiles`
--

INSERT INTO `student_profiles` (`user_id`, `program`, `year_level`, `enrollment_status`, `created_at`, `updated_at`) VALUES
(3, NULL, NULL, NULL, '2026-11-26 11:36:44', NULL),
(4, NULL, NULL, NULL, '2026-11-26 11:36:44', NULL),
(5, NULL, NULL, NULL, '2026-11-26 11:36:44', NULL),
(6, NULL, NULL, NULL, '2026-11-26 11:36:44', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `user_id` int(10) UNSIGNED NOT NULL,
  `role_id` int(10) UNSIGNED NOT NULL,
  `student_id` varchar(32) DEFAULT NULL,
  `login_id` varchar(64) NOT NULL,
  `first_name` varchar(100) NOT NULL,
  `last_name` varchar(100) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `account_status` enum('Pending','Active','Suspended','Deactivated') NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `role_id`, `student_id`, `login_id`, `first_name`, `last_name`, `email`, `password_hash`, `account_status`, `created_at`, `updated_at`) VALUES
(1, 3, NULL, 'ADMIN-01', 'System', 'Admin', 'admin@univ.edu.ph', '$2y$10$1lRu3eH/BPecZq/emT5xOeZsbe/ukbRPq3H1rP2mf3rDVGmmsz0rK', 'Active', '2026-11-04 20:05:52', '2026-11-26 11:37:37'),
(2, 2, 'EMP202612345', 'EMP202612345', 'Juan', 'Dela Cruz', 'juan.delacruz@univ.edu.ph', '$2y$10$ygietvuYIH0.e.m5Ed0cUu.DIAWOjbHfIEuOJVTLEIe22fkqxSMaq', 'Active', '2026-11-04 20:05:52', '2026-11-26 11:37:37'),
(3, 1, '202510875', '202510875', 'Eldric Vincent', 'Ponce', 'eldric.vincent.ponce@univ.edu.ph', '$2y$10$1oqDO8kS7Od3k.8vhFPSpuHNWcn87aeiyfaTrN6cVod.xbazXK.qi', 'Active', '2026-11-04 20:05:52', '2026-11-26 11:37:37'),
(4, 1, '202413709', '202413709', 'Gabrielle Angelo', 'Paet', 'gabrielle.angelo.paet@univ.edu.ph', '$2y$10$QFT95LqZnxvpXNYOD7LMD.z6aM78z9/X4ecirqrLT20Cl/pDRBsPi', 'Active', '2026-11-04 20:05:52', '2026-11-26 11:37:37'),
(5, 1, '202413898', '202413898', 'John Steven', 'Maluenda', 'john.steven.maluenda@univ.edu.ph', '$2y$10$iZbunVj6G56g4SUB3DjDvu2.zZkNtd1tX7k8lSAqIVJ0rVhHQqPte', 'Active', '2026-11-04 20:05:52', '2026-11-26 11:37:37'),
(6, 1, '202215245', '202215245', 'Brandon', 'Romingquit', 'brandon.romingquit@univ.edu.ph', '$2y$10$P7WvbxaHXwExZIXxuGHlY.scoWfDSi2e2bZACInNLP2OQIQ076tum', 'Active', '2026-11-04 20:05:52', '2026-11-26 11:37:37');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `document_categories`
--
ALTER TABLE `document_categories`
  ADD PRIMARY KEY (`category_id`),
  ADD UNIQUE KEY `uq_document_category_name` (`category_name`);

--
-- Indexes for table `document_requests`
--
ALTER TABLE `document_requests`
  ADD PRIMARY KEY (`request_id`),
  ADD KEY `fk_request_student` (`student_user_id`),
  ADD KEY `fk_request_doc_type` (`document_type_id`),
  ADD KEY `fk_request_staff` (`assigned_staff_user_id`);

--
-- Indexes for table `document_types`
--
ALTER TABLE `document_types`
  ADD PRIMARY KEY (`document_type_id`),
  ADD KEY `idx_document_types_category` (`category_id`);

--
-- Indexes for table `document_type_inclusions`
--
ALTER TABLE `document_type_inclusions`
  ADD PRIMARY KEY (`document_type_id`,`sort_order`);

--
-- Indexes for table `document_type_requirements`
--
ALTER TABLE `document_type_requirements`
  ADD PRIMARY KEY (`requirement_id`),
  ADD UNIQUE KEY `uq_document_requirement_order` (`document_type_id`,`sort_order`);

--
-- Indexes for table `messages`
--
ALTER TABLE `messages`
  ADD PRIMARY KEY (`message_id`),
  ADD KEY `fk_message_request` (`request_id`),
  ADD KEY `fk_message_sender` (`sender_user_id`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`notification_id`),
  ADD KEY `fk_notification_recipient` (`recipient_user_id`),
  ADD KEY `fk_notification_request` (`request_id`);

--
-- Indexes for table `request_status_history`
--
ALTER TABLE `request_status_history`
  ADD PRIMARY KEY (`history_id`),
  ADD KEY `fk_history_request` (`request_id`),
  ADD KEY `fk_history_user` (`changed_by_user_id`);

--
-- Indexes for table `roles`
--
ALTER TABLE `roles`
  ADD PRIMARY KEY (`role_id`),
  ADD UNIQUE KEY `role_name` (`role_name`);

--
-- Indexes for table `staff_profiles`
--
ALTER TABLE `staff_profiles`
  ADD PRIMARY KEY (`user_id`);

--
-- Indexes for table `student_profiles`
--
ALTER TABLE `student_profiles`
  ADD PRIMARY KEY (`user_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `uq_users_login_id` (`login_id`),
  ADD UNIQUE KEY `student_id` (`student_id`),
  ADD KEY `fk_user_role` (`role_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `document_categories`
--
ALTER TABLE `document_categories`
  MODIFY `category_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `document_requests`
--
ALTER TABLE `document_requests`
  MODIFY `request_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `document_types`
--
ALTER TABLE `document_types`
  MODIFY `document_type_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=41;

--
-- AUTO_INCREMENT for table `document_type_requirements`
--
ALTER TABLE `document_type_requirements`
  MODIFY `requirement_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=112;

--
-- AUTO_INCREMENT for table `messages`
--
ALTER TABLE `messages`
  MODIFY `message_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `notification_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `request_status_history`
--
ALTER TABLE `request_status_history`
  MODIFY `history_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- AUTO_INCREMENT for table `roles`
--
ALTER TABLE `roles`
  MODIFY `role_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `document_requests`
--
ALTER TABLE `document_requests`
  ADD CONSTRAINT `fk_request_doc_type` FOREIGN KEY (`document_type_id`) REFERENCES `document_types` (`document_type_id`),
  ADD CONSTRAINT `fk_request_staff` FOREIGN KEY (`assigned_staff_user_id`) REFERENCES `users` (`user_id`),
  ADD CONSTRAINT `fk_request_student` FOREIGN KEY (`student_user_id`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `document_types`
--
ALTER TABLE `document_types`
  ADD CONSTRAINT `fk_document_types_category` FOREIGN KEY (`category_id`) REFERENCES `document_categories` (`category_id`);

--
-- Constraints for table `document_type_inclusions`
--
ALTER TABLE `document_type_inclusions`
  ADD CONSTRAINT `fk_document_inclusion_parent` FOREIGN KEY (`document_type_id`) REFERENCES `document_types` (`document_type_id`) ON DELETE CASCADE;

--
-- Constraints for table `document_type_requirements`
--
ALTER TABLE `document_type_requirements`
  ADD CONSTRAINT `fk_document_requirement_type` FOREIGN KEY (`document_type_id`) REFERENCES `document_types` (`document_type_id`) ON DELETE CASCADE;

--
-- Constraints for table `messages`
--
ALTER TABLE `messages`
  ADD CONSTRAINT `fk_message_request` FOREIGN KEY (`request_id`) REFERENCES `document_requests` (`request_id`),
  ADD CONSTRAINT `fk_message_sender` FOREIGN KEY (`sender_user_id`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `fk_notification_recipient` FOREIGN KEY (`recipient_user_id`) REFERENCES `users` (`user_id`),
  ADD CONSTRAINT `fk_notification_request` FOREIGN KEY (`request_id`) REFERENCES `document_requests` (`request_id`);

--
-- Constraints for table `request_status_history`
--
ALTER TABLE `request_status_history`
  ADD CONSTRAINT `fk_history_request` FOREIGN KEY (`request_id`) REFERENCES `document_requests` (`request_id`),
  ADD CONSTRAINT `fk_history_user` FOREIGN KEY (`changed_by_user_id`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `staff_profiles`
--
ALTER TABLE `staff_profiles`
  ADD CONSTRAINT `fk_staff_profile_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `student_profiles`
--
ALTER TABLE `student_profiles`
  ADD CONSTRAINT `fk_student_profile_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `users`
--
ALTER TABLE `users`
  ADD CONSTRAINT `fk_user_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`role_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
