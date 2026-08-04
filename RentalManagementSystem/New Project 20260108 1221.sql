-- MySQL Administrator dump 1.4
--
-- ------------------------------------------------------
-- Server version	5.5.25a


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8 */;

/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;


--
-- Create schema rental_management
--

CREATE DATABASE IF NOT EXISTS rental_management;
USE rental_management;

--
-- Definition of table `admin`
--

DROP TABLE IF EXISTS `admin`;
CREATE TABLE `admin` (
  `admin_id` int(11) NOT NULL AUTO_INCREMENT,
  `email` varchar(100) DEFAULT NULL,
  `password` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`admin_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=latin1;

--
-- Dumping data for table `admin`
--

/*!40000 ALTER TABLE `admin` DISABLE KEYS */;
INSERT INTO `admin` (`admin_id`,`email`,`password`) VALUES 
 (1,'admin@gmail.com','admin');
/*!40000 ALTER TABLE `admin` ENABLE KEYS */;


--
-- Definition of table `agreement`
--

DROP TABLE IF EXISTS `agreement`;
CREATE TABLE `agreement` (
  `agreement_id` int(11) NOT NULL AUTO_INCREMENT,
  `request_id` int(11) NOT NULL,
  `tenant_id` int(11) NOT NULL,
  `owner_id` int(11) NOT NULL,
  `property_id` int(11) NOT NULL,
  `agreement_type` enum('RENT','LEASE') NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date DEFAULT NULL,
  `rent_due_day` int(11) DEFAULT NULL,
  `rent_amount` decimal(10,2) DEFAULT NULL,
  `lease_amount` decimal(10,2) DEFAULT NULL,
  `advance_amount` decimal(10,2) DEFAULT NULL,
  `refundable_advance` decimal(10,2) DEFAULT '0.00',
  `terms` text,
  `owner_signed` tinyint(1) DEFAULT '0',
  `tenant_signed` tinyint(1) DEFAULT '0',
  `status` enum('ACTIVE','PAYMENT_DUE','PAID','EXPIRED','TERMINATED','ADVANCE') DEFAULT 'ADVANCE',
  `terminated_at` timestamp NULL DEFAULT NULL,
  `termination_reason` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `next_due_date` date DEFAULT NULL,
  `agreement_hash` varchar(255) DEFAULT NULL,
  `blockchain_tx` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`agreement_id`)
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=latin1;

--
-- Dumping data for table `agreement`
--

/*!40000 ALTER TABLE `agreement` DISABLE KEYS */;
INSERT INTO `agreement` (`agreement_id`,`request_id`,`tenant_id`,`owner_id`,`property_id`,`agreement_type`,`start_date`,`end_date`,`rent_due_day`,`rent_amount`,`lease_amount`,`advance_amount`,`refundable_advance`,`terms`,`owner_signed`,`tenant_signed`,`status`,`terminated_at`,`termination_reason`,`created_at`,`next_due_date`,`agreement_hash`,`blockchain_tx`) VALUES 
 (29,45,6,7,46,'LEASE','2026-01-05','2027-01-05',5,'0.00','500000.00','0.00','0.00','1. This is a LEASE agreement valid for one year.\r\n2. Lease amount must be paid yearly after expiry.\r\n3. Early termination may lead to deductions from advance.\r\n4. Property must be returned in good condition.\r\n5. Lease renewal requires owner approval.',0,0,'TERMINATED','2026-01-05 12:11:43',NULL,'2026-01-05 12:09:11','2027-01-05',NULL,NULL),
 (30,44,6,7,45,'RENT','2026-01-05','2027-01-05',5,'4800.00','0.00','10000.00','10000.00','1. This is a RENT agreement with monthly payment.\r\n2. Rent must be paid on or before the 5th of every month.\r\n3. Advance amount is refundable after deductions.\r\n4. Agreement renews every month unless terminated.\r\n5. Late payment may attract penalties.',0,0,'ACTIVE',NULL,NULL,'2026-01-05 13:45:47','2026-02-05',NULL,NULL),
 (31,46,6,7,47,'RENT','2026-01-05','2027-01-05',5,'8000.00','0.00','15000.00','15000.00','1. This is a RENT agreement with monthly payment.\r\n2. Rent must be paid on or before the 5th of every month.\r\n3. Advance amount is refundable after deductions.\r\n4. Agreement renews every month unless terminated.\r\n5. Late payment may attract penalties.',0,0,'ADVANCE',NULL,NULL,'2026-01-05 16:02:17',NULL,NULL,NULL),
 (32,47,6,6,48,'LEASE','2026-01-07','2027-01-07',5,'0.00','430000.00','0.00','0.00','1. This is a LEASE agreement valid for one year.\r\n2. Lease amount must be paid yearly after expiry.\r\n3. Early termination may lead to deductions from advance.\r\n4. Property must be returned in good condition.\r\n5. Lease renewal requires owner approval.',0,0,'ACTIVE',NULL,NULL,'2026-01-07 17:04:06','2027-01-07',NULL,NULL);
/*!40000 ALTER TABLE `agreement` ENABLE KEYS */;


--
-- Definition of table `agreement_versions`
--

DROP TABLE IF EXISTS `agreement_versions`;
CREATE TABLE `agreement_versions` (
  `version_id` int(11) NOT NULL AUTO_INCREMENT,
  `request_id` int(11) NOT NULL,
  `version_no` int(11) NOT NULL,
  `agreement_file` varchar(255) NOT NULL,
  `action_by` enum('TENANT','OWNER','SYSTEM') NOT NULL,
  `action_type` enum('CREATED','RENEWED','TERMINATED','UPDATED') NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`version_id`),
  KEY `request_id` (`request_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Dumping data for table `agreement_versions`
--

/*!40000 ALTER TABLE `agreement_versions` DISABLE KEYS */;
/*!40000 ALTER TABLE `agreement_versions` ENABLE KEYS */;


--
-- Definition of table `feedback`
--

DROP TABLE IF EXISTS `feedback`;
CREATE TABLE `feedback` (
  `feedback_id` int(11) NOT NULL AUTO_INCREMENT,
  `from_role` enum('TENANT','OWNER') NOT NULL,
  `from_id` int(11) NOT NULL,
  `to_role` enum('TENANT','OWNER') NOT NULL,
  `to_id` int(11) NOT NULL,
  `agreement_id` int(11) NOT NULL,
  `rating` int(11) DEFAULT NULL,
  `comments` text,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`feedback_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=latin1;

--
-- Dumping data for table `feedback`
--

/*!40000 ALTER TABLE `feedback` DISABLE KEYS */;
INSERT INTO `feedback` (`feedback_id`,`from_role`,`from_id`,`to_role`,`to_id`,`agreement_id`,`rating`,`comments`,`created_at`) VALUES 
 (1,'OWNER',6,'TENANT',6,32,5,'good','2026-01-07 18:42:58');
/*!40000 ALTER TABLE `feedback` ENABLE KEYS */;


--
-- Definition of table `notification`
--

DROP TABLE IF EXISTS `notification`;
CREATE TABLE `notification` (
  `notification_id` int(11) NOT NULL AUTO_INCREMENT,
  `tenant_id` int(11) NOT NULL,
  `message` varchar(255) DEFAULT NULL,
  `notify_date` date DEFAULT NULL,
  `is_read` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`notification_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Dumping data for table `notification`
--

/*!40000 ALTER TABLE `notification` DISABLE KEYS */;
/*!40000 ALTER TABLE `notification` ENABLE KEYS */;


--
-- Definition of table `owner`
--

DROP TABLE IF EXISTS `owner`;
CREATE TABLE `owner` (
  `owner_id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `password` varchar(100) DEFAULT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `aadhar_number` varchar(12) DEFAULT NULL,
  `property_address` text,
  `status` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`owner_id`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `aadhar_number` (`aadhar_number`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=latin1;

--
-- Dumping data for table `owner`
--

/*!40000 ALTER TABLE `owner` DISABLE KEYS */;
INSERT INTO `owner` (`owner_id`,`name`,`email`,`password`,`phone`,`aadhar_number`,`property_address`,`status`) VALUES 
 (6,'suresh','suresh@gmail.com','000','01234567654','987964654165','chennai,T-nagar','APPROVED'),
 (7,'naresh','naresh@gmail.com','000','07338723231','498479879879','3rd Floor, Upstairs Hotel Murugan Idly, 78, N Usman Rd, T. Nagar, Chennai, Tamil Nadu 600017','APPROVED');
/*!40000 ALTER TABLE `owner` ENABLE KEYS */;


--
-- Definition of table `payments`
--

DROP TABLE IF EXISTS `payments`;
CREATE TABLE `payments` (
  `payment_id` int(11) NOT NULL AUTO_INCREMENT,
  `agreement_id` int(11) NOT NULL,
  `request_id` int(11) NOT NULL,
  `tenant_id` int(11) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `payment_for` enum('ADVANCE','RENT','LEASE','REFUND','SETTLEMENT') NOT NULL,
  `payment_status` enum('PAID','FAILED','NOT PAID') DEFAULT 'NOT PAID',
  `blockchain_tx` varchar(100) DEFAULT NULL,
  `paid_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `billing_month` date DEFAULT NULL,
  PRIMARY KEY (`payment_id`),
  KEY `agreement_id` (`agreement_id`),
  CONSTRAINT `payments_ibfk_1` FOREIGN KEY (`agreement_id`) REFERENCES `agreement` (`agreement_id`)
) ENGINE=InnoDB AUTO_INCREMENT=45 DEFAULT CHARSET=latin1;

--
-- Dumping data for table `payments`
--

/*!40000 ALTER TABLE `payments` DISABLE KEYS */;
INSERT INTO `payments` (`payment_id`,`agreement_id`,`request_id`,`tenant_id`,`amount`,`payment_for`,`payment_status`,`blockchain_tx`,`paid_at`,`billing_month`) VALUES 
 (40,29,45,6,'500000.00','LEASE','PAID',NULL,'2026-01-05 12:10:39',NULL),
 (41,29,45,6,'500000.00','REFUND','PAID',NULL,'2026-01-05 12:24:39',NULL),
 (42,30,44,6,'10000.00','ADVANCE','PAID',NULL,'2026-01-05 14:03:38',NULL),
 (43,30,44,6,'4800.00','RENT','PAID',NULL,'2026-01-05 14:03:38',NULL),
 (44,32,47,6,'430000.00','LEASE','PAID',NULL,'2026-01-07 17:06:18',NULL);
/*!40000 ALTER TABLE `payments` ENABLE KEYS */;


--
-- Definition of table `properties`
--

DROP TABLE IF EXISTS `properties`;
CREATE TABLE `properties` (
  `property_id` int(11) NOT NULL AUTO_INCREMENT,
  `owner_id` int(11) NOT NULL,
  `title` varchar(200) NOT NULL,
  `type` enum('RENT','LEASE') NOT NULL,
  `price` double NOT NULL,
  `image` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `area` int(50) unsigned DEFAULT NULL,
  `location` varchar(45) DEFAULT NULL,
  PRIMARY KEY (`property_id`),
  KEY `fk_owner_property` (`owner_id`),
  CONSTRAINT `fk_owner_property` FOREIGN KEY (`owner_id`) REFERENCES `owner` (`owner_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=49 DEFAULT CHARSET=latin1;

--
-- Dumping data for table `properties`
--

/*!40000 ALTER TABLE `properties` DISABLE KEYS */;
INSERT INTO `properties` (`property_id`,`owner_id`,`title`,`type`,`price`,`image`,`created_at`,`area`,`location`) VALUES 
 (45,7,'a','RENT',4800,'1767594630192_Untitled Diagram - 2025-12-24T164219.941.jpg','2026-01-05 12:00:30',1200,'chennai'),
 (46,7,'b','LEASE',500000,'1767594700715_Untitled Diagram - 2025-12-16T123412.261.jpg','2026-01-05 12:01:40',700,'chennai'),
 (47,7,'v','RENT',8000,'1767609114934_Untitled Diagram - 2025-12-30T182552.511.jpg','2026-01-05 16:01:54',1200,'chennai'),
 (48,6,'LAND','LEASE',430000,'1767785166009_Untitled Diagram - 2026-01-06T103024.156.jpg','2026-01-07 16:56:06',1000,'chennai');
/*!40000 ALTER TABLE `properties` ENABLE KEYS */;


--
-- Definition of table `property_request`
--

DROP TABLE IF EXISTS `property_request`;
CREATE TABLE `property_request` (
  `request_id` int(11) NOT NULL AUTO_INCREMENT,
  `tenant_id` int(11) NOT NULL,
  `property_id` int(11) NOT NULL,
  `owner_id` int(11) NOT NULL,
  `status` enum('PENDING','OWNER_ACCEPTED','TENANT_ACCEPTED','REJECTED','TERMINATED','COMPLETED','ACCEPTED','RENEWED','SETTLEMENT_PAID') DEFAULT 'PENDING',
  `request_date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `agreement_file` varchar(255) DEFAULT NULL,
  `tenant_signed_at` datetime DEFAULT NULL,
  `owner_signed_at` datetime DEFAULT NULL,
  `blockchain_tx` varchar(255) DEFAULT NULL,
  `renewed_until` date DEFAULT NULL,
  `terminated_at` datetime DEFAULT NULL,
  `agreement_type` enum('NEW','RENEWAL','TERMINATED') DEFAULT 'NEW',
  `rent_amount` decimal(10,2) DEFAULT NULL,
  `deposit_amount` decimal(10,2) DEFAULT NULL,
  `settlement_amount` decimal(10,2) DEFAULT NULL,
  `payment_status` enum('PENDING','PAID','NOT PAID') DEFAULT 'PENDING',
  `agreement_cid` varchar(255) DEFAULT NULL,
  `agreement_file1` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`request_id`)
) ENGINE=InnoDB AUTO_INCREMENT=48 DEFAULT CHARSET=latin1;

--
-- Dumping data for table `property_request`
--

/*!40000 ALTER TABLE `property_request` DISABLE KEYS */;
INSERT INTO `property_request` (`request_id`,`tenant_id`,`property_id`,`owner_id`,`status`,`request_date`,`agreement_file`,`tenant_signed_at`,`owner_signed_at`,`blockchain_tx`,`renewed_until`,`terminated_at`,`agreement_type`,`rent_amount`,`deposit_amount`,`settlement_amount`,`payment_status`,`agreement_cid`,`agreement_file1`) VALUES 
 (44,6,45,7,'COMPLETED','2026-01-05 12:00:46','agreement_44_signed.pdf','2026-01-05 13:47:07','2026-01-05 13:47:22','0xb1126e17add407023c971c50e36c504074983ae4a48d86b1b6f5f4fdf67cab48',NULL,NULL,'NEW','4800.00',NULL,NULL,'PENDING','7085b2828193306ac3e2dd96491cb7c1','https://s3.filebase.com/rental-agreements/agreements/agreement_44_signed.pdf'),
 (45,6,46,7,'SETTLEMENT_PAID','2026-01-05 12:01:53','agreement_45_terminated.pdf','2026-01-05 12:09:29','2026-01-05 12:09:42','0x246e148ab4bdb6158022f8c6d8867764a6a6430c318ee1294fc8f1c287d84d0a',NULL,NULL,'NEW',NULL,'500000.00','500000.00','PAID','546c92dce7b42a271b9f2556e72d25ef','https://s3.filebase.com/rental-agreements/agreements/agreement_45_terminated.pdf'),
 (46,6,47,7,'COMPLETED','2026-01-05 16:02:01','agreement_46_signed.pdf','2026-01-05 16:02:34','2026-01-05 16:02:45','0xdb2eca95c7bde5d59705bd8524806c1ac586afc2ecc8c9edb79a46b6f141accb',NULL,NULL,'NEW','8000.00',NULL,NULL,'PENDING','QmQR4duD3GJisgNP4bdGBQa1gtLWtrMMFMpgtYZMnkFpfK','https://ipfs.filebase.io/ipfs/QmQR4duD3GJisgNP4bdGBQa1gtLWtrMMFMpgtYZMnkFpfK'),
 (47,6,48,6,'COMPLETED','2026-01-07 16:56:49','agreement_47_signed.pdf','2026-01-07 17:04:33','2026-01-07 17:05:33','0x5b9090cca4f7f17123b3f7209b8d369613afa8076962a924400bb3e31e2cdb80',NULL,NULL,'NEW',NULL,'430000.00',NULL,'PENDING','QmdxSo2QTJMrTZWNeq5RNg5hdSZp349DRqqXTdMbuTYmSR','https://ipfs.filebase.io/ipfs/QmdxSo2QTJMrTZWNeq5RNg5hdSZp349DRqqXTdMbuTYmSR');
/*!40000 ALTER TABLE `property_request` ENABLE KEYS */;


--
-- Definition of table `tenant`
--

DROP TABLE IF EXISTS `tenant`;
CREATE TABLE `tenant` (
  `tenant_id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `password` varchar(100) DEFAULT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `aadhar_number` varchar(12) DEFAULT NULL,
  `address` text,
  PRIMARY KEY (`tenant_id`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `aadhar_number` (`aadhar_number`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=latin1;

--
-- Dumping data for table `tenant`
--

/*!40000 ALTER TABLE `tenant` DISABLE KEYS */;
INSERT INTO `tenant` (`tenant_id`,`name`,`email`,`password`,`phone`,`aadhar_number`,`address`) VALUES 
 (6,'sanjay','sanjay@gmail.com','000','01234567654','498479879879','4/46, Lajapathirai street');
/*!40000 ALTER TABLE `tenant` ENABLE KEYS */;


--
-- Definition of table `termination`
--

DROP TABLE IF EXISTS `termination`;
CREATE TABLE `termination` (
  `termination_id` int(11) NOT NULL AUTO_INCREMENT,
  `agreement_id` int(11) NOT NULL,
  `termination_date` date NOT NULL,
  `pending_amount` decimal(10,2) DEFAULT NULL,
  `refund_amount` decimal(10,2) DEFAULT NULL,
  `remarks` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`termination_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Dumping data for table `termination`
--

/*!40000 ALTER TABLE `termination` DISABLE KEYS */;
/*!40000 ALTER TABLE `termination` ENABLE KEYS */;




/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
