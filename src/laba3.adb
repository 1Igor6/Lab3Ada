with Ada.Text_IO; use Ada.Text_IO;

procedure laba3 is

   Producers_Count : constant Integer := 3;
   Consumers_Count : constant Integer := 2;

   Storage_Size : constant Integer := 3;
   Items_Needed : constant Integer := 20;

   Items_Now : Integer := 0;

   type Storage_Array is array (1 .. Storage_Size) of Integer;
   Storage : Storage_Array;
   Storage_Count : Integer := 0;

   protected type Semaphore (Initial : Integer) is
      entry Wait;
      procedure Release;
   private
      Count : Integer := Initial;
   end Semaphore;

   protected body Semaphore is

      entry Wait when Count > 0 is
      begin
         Count := Count - 1;
      end Wait;

      procedure Release is
      begin
         Count := Count + 1;
      end Release;

   end Semaphore;

   Mutex : Semaphore (1);
   Work_Space : Semaphore (Storage_Size);
   Available_Products : Semaphore (0);

   task type Producer (Index : Integer; Amount : Integer);
   task type Consumer (Index : Integer; Amount : Integer);

   task body Producer is
   begin
      for I in 1 .. Amount loop
         Work_Space.Wait;
         Mutex.Wait;

         Storage_Count := Storage_Count + 1;
         Storage (Storage_Count) := Items_Now;

         Put_Line
           ("Producer" & Integer'Image (Index) &
            " added item" & Integer'Image (Items_Now));

         Items_Now := Items_Now + 1;

         Mutex.Release;
         Available_Products.Release;
      end loop;
   end Producer;

   task body Consumer is
      Item : Integer;
   begin
      for I in 1 .. Amount loop
         Available_Products.Wait;
         delay 1.0;
         Mutex.Wait;

         Item := Storage (1);

         for J in 1 .. Storage_Count - 1 loop
            Storage (J) := Storage (J + 1);
         end loop;

         Storage_Count := Storage_Count - 1;

         Mutex.Release;

         Put_Line
           ("Consumer" & Integer'Image (Index) &
            " took item" & Integer'Image (Item));

         Work_Space.Release;
      end loop;
   end Consumer;

   type Producer_Access is access Producer;
   type Consumer_Access is access Consumer;

   Producers : array (1 .. Producers_Count) of Producer_Access;
   Consumers : array (1 .. Consumers_Count) of Consumer_Access;

begin

   for I in 1 .. Producers_Count loop
      declare
         Temp_Chunk : constant Integer := Items_Needed / Producers_Count;
         Remainder : constant Integer := Items_Needed mod Producers_Count;

         Chunk : constant Integer :=
           (if I = Producers_Count then Temp_Chunk + Remainder
            else Temp_Chunk);
      begin
         Producers (I) := new Producer (I, Chunk);
      end;
   end loop;

   for I in 1 .. Consumers_Count loop
      declare
         Temp_Chunk : constant Integer := Items_Needed / Consumers_Count;
         Remainder : constant Integer := Items_Needed mod Consumers_Count;

         Chunk : constant Integer :=
           (if I = Consumers_Count then Temp_Chunk + Remainder
            else Temp_Chunk);
      begin
         Consumers (I) := new Consumer (I, Chunk);
      end;
   end loop;

end laba3;