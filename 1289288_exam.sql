
--31.   Create a 3NF database and tables by writing sql script as follows: 
--Database Name: InventoryDB, Data File Name: InventoryDB _Data_1, 
--Log File Name: InventoryDB _Log_1, Location: default database file location, Size
--(data file: 25mb, log file: 2mb), Maximum size (data file: 100mb, log file: 50mb),
--File growth (data file: 5%, log file: 1mb)


create database InventoryDB
on primary
(
name = 'InventoryDB _Data_1',
filename = N'C:\Program Files\Microsoft SQL Server\MSSQL15.SQLEXPRESS\MSSQL\DATA\InventoryDB _Data_1.mdf',
size = 25mb,
maxsize = 100mb,
filegrowth = 5%
)
log on
(
name = 'InventoryDB _Log_1',
filename = N'C:\Program Files\Microsoft SQL Server\MSSQL15.SQLEXPRESS\MSSQL\DATA\InventoryDB _Data_1.ldf',
size = 2mb,
maxsize = 50mb,
filegrowth = 1mb
)


--32.   Create a stored procedure by writing script to insert, update and delete records into a table that
--has foreign key. The procedure must have input & output parameter and return type.

create table player
(
player_id int not null primary key identity(210, 1),
p_name nvarchar(50) not null,
player_age int,
player_status nvarchar(50) not null,
)
create table playerDetails
(
detail_id int not null primary key identity(1,1),
p_id int foreign key references player(player_id),
player_nationality nvarchar(50),
player_type nvarchar(30),
constraint FK_PlayerDetails_player foreign key (p_id) references player(player_id) on delete cascade
)

create proc sp_managePlayer
(
@player_id int = null,
@name nvarchar(50) = null,
@age int = null,
@status nvarchar(50) = null,
@nationality nvarchar(50) = null,
@type nvarchar(30) = null,
@token nvarchar(2),
@p_output int output
)
As

begin
	set NOCOUNT on;

	--insert
	if @token = 'in'
		begin
			insert into player(p_name,player_age,player_status)
			values (@name,@age,@status);

			set @p_output = SCOPE_IDENTITY();

			insert into playerDetails(p_id,player_nationality,player_type)
			values(@p_output,@nationality,@type);
		end

	else if @token = 'up'
		begin

			update player
			set
				p_name = @name,
				player_age = @age,
				player_status = @status
				where player_id = @player_id;

			update playerDetails
			set
				player_nationality = @nationality,
				player_type = @type
				where p_id = @player_id
		end

		else if @token = 'de'
			begin
				delete from player where player_id = @player_id;

				set @p_output = @player_id;
			end

		else
			begin
				set @p_output = -1;
			end
end

	declare @out int;
	exec sp_managePlayer
		@token = 'in',
		@name = 'Messi',
		@age = 40,
		@status = 'good',
		@nationality = 'Argentina',
		@type = 'Footboller',
		@p_output = @out output;
	select @out as insertedPlayerID;


	DECLARE @out INT;
	EXEC sp_managePlayer 
		@token = 'up',
		@player_id = 211,
		@name = 'Mashrafe Mortaza',
		@age = 40,
		@status = 'Retired',
		@nationality = 'Bangladeshi',
		@type = 'Bowler',
		@p_output = @out OUTPUT;
	SELECT @out AS UpdatedPlayerID;


	declare @out int;
	exec sp_managePlayer
		@token = 'de',
		@player_id = 210,
		@p_output = @out output;
		select @out as DeletedPlayerID;


		select * from dbo.player p inner join dbo.playerDetails pd on p.player_id = pd.p_id



--33.   Use transaction in the procedure.

CREATE PROCEDURE sp_Player
(
    @player_id INT = NULL,
    @name NVARCHAR(50) = NULL,
    @age INT = NULL,
    @status NVARCHAR(50) = NULL,
    @nationality NVARCHAR(50) = NULL,
    @type NVARCHAR(30) = NULL,
    @token NVARCHAR(2),
    @p_output INT OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;  

        -- Insert
        IF @token = 'in'
        BEGIN
            INSERT INTO player(p_name, player_age, player_status)
            VALUES (@name, @age, @status);

            SET @p_output = SCOPE_IDENTITY();  

            INSERT INTO playerDetails(p_id, player_nationality, player_type)
            VALUES(@p_output, @nationality, @type);
        END

        -- Update
        ELSE IF @token = 'up'
        BEGIN
            UPDATE player
            SET p_name = @name,
                player_age = @age,
                player_status = @status
            WHERE player_id = @player_id;

            UPDATE playerDetails
            SET player_nationality = @nationality,
                player_type = @type
            WHERE p_id = @player_id;

            SET @p_output = @player_id;
        END

        -- Delete
        ELSE IF @token = 'de'
        BEGIN
            DELETE FROM player WHERE player_id = @player_id;
            SET @p_output = @player_id;
        END

        -- Invalid Token
        ELSE
        BEGIN
            SET @p_output = -1;
        END

        COMMIT TRANSACTION;  
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;  
        SET @p_output = -1;   
    END CATCH
END;



--34.   Create an encrypted View with binding a schema
	
	create view dbo.vw_playerDetails
	with schemabinding, Encryption
	as
	select
	player_id,
	p_name,
	player_age,
	player_status
	from dbo.player

	SELECT * FROM dbo.vw_PlayerDetails;



--35.   Create a –  a.       scalar-valued function with input parameter.
--b.       table-valued function with input parameter.
--c.       multi-statement table-valued function with input parameter.


-- scalar-valued
CREATE FUNCTION dbo.fn_GetPlayerStatus
(
    @playerAge INT
)
RETURNS NVARCHAR(50)
AS
BEGIN
    DECLARE @status NVARCHAR(50);

    IF @playerAge < 20
        SET @status = 'Young';
    ELSE IF @playerAge BETWEEN 20 AND 35
        SET @status = 'Prime';
    ELSE
        SET @status = 'Experienced';

    RETURN @status;
END;


--Table-Valued Function
CREATE FUNCTION dbo.fn_GetPlayersAboveAge
(
    @minAge INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT player_id, p_name, player_age, player_status
    FROM dbo.Player
    WHERE player_age > @minAge
);


--multi-statement
CREATE FUNCTION dbo.fn_GetPlayersWithStatus
(
    @minAge INT
)
RETURNS @PlayerTable TABLE
(
    player_id INT,
    p_name NVARCHAR(50),
    player_age INT,
    player_status NVARCHAR(50),
    status_label NVARCHAR(50)
)
AS
BEGIN
    INSERT INTO @PlayerTable (player_id, p_name, player_age, player_status, status_label)
    SELECT 
        player_id,
        p_name,
        player_age,
        player_status,
        CASE 
            WHEN player_age < 20 THEN 'Young'
            WHEN player_age BETWEEN 20 AND 35 THEN 'Prime'
            ELSE 'Experienced'
        END AS status_label
    FROM dbo.Player
    WHERE player_age >= @minAge;

    RETURN;
END;




--36.   Create an INSTEAD OF trigger to raise an error if any one tries to update or delete more one record at a time.
--Project (DDL & DML)

CREATE TABLE Project
(
    project_id INT PRIMARY KEY IDENTITY(1,1),
    project_name NVARCHAR(100),
    start_date DATE,
    end_date DATE
);

-- Sample Data
INSERT INTO Project (project_name, start_date, end_date)
VALUES 
('Project A', '2025-01-01', '2025-06-30'),
('Project B', '2025-02-01', '2025-07-31'),
('Project C', '2025-03-01', '2025-08-31');


-- INSTEAD OF UPDATE Trigger
CREATE TRIGGER trg_Project_Update
ON Project
INSTEAD OF UPDATE
AS
BEGIN
    IF (SELECT COUNT(*) FROM inserted) > 1
    BEGIN
        RAISERROR('Cannot update more than one row at a time.', 16, 1);
        RETURN;
    END
    ELSE
    BEGIN
        -- Allow update for single row
        UPDATE p
        SET 
            project_name = i.project_name,
            start_date = i.start_date,
            end_date = i.end_date
        FROM Project p
        INNER JOIN inserted i ON p.project_id = i.project_id;
    END
END;
GO

-- INSTEAD OF DELETE Trigger
CREATE TRIGGER trg_Project_Delete
ON Project
INSTEAD OF DELETE
AS
BEGIN
    IF (SELECT COUNT(*) FROM deleted) > 1
    BEGIN
        RAISERROR('Cannot delete more than one row at a time.', 16, 1);
        RETURN;
    END
    ELSE
    BEGIN
        -- Allow delete for single row
        DELETE p
        FROM Project p
        INNER JOIN deleted d ON p.project_id = d.project_id;
    END
END;
GO


UPDATE Project
SET project_name = 'Project A Updated'
WHERE project_id = 1;
-- Success


UPDATE Project
SET project_name = 'Test Multiple Update';
-- Error: Cannot update more than one row at a time.


DELETE FROM Project
WHERE project_id = 2;
-- Success


DELETE FROM Project;


select * from dbo.project
-- Error: Cannot delete more than one row at a time.



--simple insert update delete table rows
insert into player(p_name,player_age,player_status)
values('kaka',30,'Active')


select * from dbo.player

update player set player_age = 35
where player_id = 211

delete from player
where player_id = 211

--simple procedure

create proc sp_insertPlayer
(
@name nvarchar(50),
@age int,
@status nvarchar(50)
)
as
begin
insert into player(p_name,player_age,player_status)
values(@name,@age,@status)

end

exec sp_insertPlayer
'Neymar',40,'Active'



create proc addPlayer
(
@name nvarchar(50),
@age int,
@status nvarchar(50)
)
as
begin
insert into player (p_name, player_age , player_status)
values (@name , @age , @status)

end

exec addPlayer
'Sakib', 40 , 'Active'

select * from dbo.player

--with output perameter

create proc insertPlayer
(
@name nvarchar(50),
@age int,
@status nvarchar(50),
@outputId int output
)
as
begin
insert into player(p_name,player_age,player_status)
values(@name,@age,@status)

set @outputId = SCOPE_IDENTITY()

end


declare @id int

exec insertPlayer
'Messi',38,'Active',
@id output

select @id

select * from dbo.player


create proc sp_addPlayer
(
@name nvarchar(50),
@age int,
@status nvarchar(50),
@outputId int output
)
as
begin
insert into player(p_name,player_age,player_status)
values(@name,@age,@status)

set @outputId = SCOPE_IDENTITY()

end

declare @id int
exec sp_addPlayer
'ifty',25,'Active',
@id output

select @id


--now update

create proc sp_updatePlayer
(
@id int,
@name nvarchar(50),
@age int,
@status nvarchar(50)
)
as
begin
update player
set
p_name = @name,
player_age = @age
where player_id = @id

end

exec sp_updatePlayer
@id = 212,
@name = 'iftekher',
@age = 25,
@status = 'regular'


select * from dbo.player

--delete

create proc sp_delPlayer
(
@id int
)
as
begin
delete from player
where player_id = @id

end

exec sp_delPlayer
@id = 212

select * from dbo.player