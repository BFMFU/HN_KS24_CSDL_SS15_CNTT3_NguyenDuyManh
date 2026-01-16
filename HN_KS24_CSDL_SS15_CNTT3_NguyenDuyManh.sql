
DROP DATABASE IF EXISTS StudentManagement;
CREATE DATABASE StudentManagement;
USE StudentManagement;

-- Table: Students
CREATE TABLE Students (
    StudentID CHAR(5) PRIMARY KEY,
    FullName VARCHAR(50) NOT NULL,
    TotalDebt DECIMAL(10,2) DEFAULT 0
);

-- Table: Subjects
CREATE TABLE Subjects (
    SubjectID CHAR(5) PRIMARY KEY,
    SubjectName VARCHAR(50) NOT NULL,
    Credits INT CHECK (Credits > 0)
);

-- Table: Grades
CREATE TABLE Grades (
    StudentID CHAR(5),
    SubjectID CHAR(5),
    Score DECIMAL(4,2) CHECK (Score BETWEEN 0 AND 10),
    PRIMARY KEY (StudentID, SubjectID),
    CONSTRAINT FK_Grades_Students FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    CONSTRAINT FK_Grades_Subjects FOREIGN KEY (SubjectID) REFERENCES Subjects(SubjectID)
);

-- Table: GradeLog
CREATE TABLE GradeLog (
    LogID INT PRIMARY KEY AUTO_INCREMENT,
    StudentID CHAR(5),
    OldScore DECIMAL(4,2),
    NewScore DECIMAL(4,2),
    ChangeDate DATETIME DEFAULT CURRENT_TIMESTAMP
);


-- Insert Students
INSERT INTO Students (StudentID, FullName, TotalDebt) VALUES 
('SV01', 'Ho Khanh Linh', 5000000),
('SV03', 'Tran Thi Khanh Huyen', 0);

-- Insert Subjects
INSERT INTO Subjects (SubjectID, SubjectName, Credits) VALUES 
('SB01', 'Co so du lieu', 3),
('SB02', 'Lap trinh Java', 4),
('SB03', 'Lap trinh C', 3);

-- Insert Grades
INSERT INTO Grades (StudentID, SubjectID, Score) VALUES 
('SV01', 'SB01', 8.5),
('SV03', 'SB02', 3.0); 
-- Câu 1:
delimiter $$ 

create trigger tg_checkScore before insert on grades for each row 
begin 
	if (new.score) < 0 then set new.score =0 ;
    elseif (new.score) >10 then set new.score=10;
    end if ;
end $$
delimiter ;

select * from grades;
INSERT INTO Grades (StudentID, SubjectID, Score) VALUES 
('SV01', 'SB03', 11.5);
-- câu 2:
select * from students;
start transaction;

insert into Students(StudentID, FullName, TotalDebt) VALUES 
('SV02', 'Ha Bich Ngoc', 0);

update students
set totaldebt =5000000
where studentid like 'SV02';

commit;
select * from students;
-- Câu 3:
delimiter $$ 

create trigger tg_LogGradeUpdate after update on grades for each row 
begin 
	insert into GradeLog(StudentID, OldScore, NewScore, ChangeDate)
    values (New.studentid, old.score, new.score, now());
end $$
delimiter ;
update grades
set score = 5
where studentid like 'SV03' and SubjectID like 'SB02';
select * from GradeLog;

-- Câu 4:
delimiter $$ 
create procedure sp_PayTuition()
begin
	declare after_minus_debt DECIMAL(10,2);
	start transaction;
    update students
    set totaldebt=totaldebt-2000000
    where studentid like 'SV01';
    select totaldebt into after_minus_debt from students where studentid like 'SV01' ;
	if(after_minus_debt<0) then 
--     signal sqlstate '45000' set message_text = 'Totaldebt không được âm';
    rollback ;
    else commit;
    end if;
end$$
delimiter ;
select * from students;
-- drop procedure sp_PayTuition;
-- update students
-- set totaldebt=5000000
-- where studentid like 'SV01';
call sp_PayTuition();

-- Câu 5:
delimiter $$ 
create trigger tg_PreventPassUpdate before update on grades for each row
begin
	if(old.score>=4) then 
    signal sqlstate '45000' set message_text = 'Đã qua môn không được sửa điểm';
    end if;
end$$
delimiter ;

update grades
set score=6
where studentid like 'SV01' and subjectid like 'SB01';

-- Câu 6:
delimiter $$ 
create procedure sp_DeleteStudentGrade(in p_StudentID CHAR(5), in p_subjectid CHAR(5))
begin
	start transaction;
    
    insert into GradeLog(StudentID, OldScore, NewScore, ChangeDate)
	select studentid, score, null, now()
	from grades
	where studentid like p_StudentID
	  and subjectid like p_subjectid;
    delete from grades where studentid like p_StudentID and subjectid like p_subjectid;
    if (ROW_COUNT()=0) then rollback;
    else commit ;
    end if;
end$$
delimiter ;
drop procedure sp_DeleteStudentGrade;
call sp_DeleteStudentGrade('SV01', 'SB03');
select * from grades;
