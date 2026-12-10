library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity Control is
    port (
        opcode      : in std_logic_vector(6 downto 0);
        funct3      : in std_logic_vector(2 downto 0);
        funct7      : in std_logic_vector(6 downto 0);
        ToRegister  : out std_logic_vector(2 downto 0);
        MemWrite    : out std_logic;
        ALUOp       : out std_logic_vector(2 downto 0);
        StoreSel    : out std_logic;
        ALUSrc      : out std_logic;
        WriteReg    : out std_logic;
        MulOp       : out std_logic;
        MemRead     : out std_logic;
        MuxCctrl    : out std_logic;
        Branch      : out std_logic
    );
end entity Control;

architecture arch_Control of Control is

begin
    process( opcode, funct7, funct3 )
    begin
        case opcode is
            when "0110011" =>                           --R-type
                case funct3 is
                    when "000" =>
                        case funct7 is
                            when "0000000" =>               --ADD
                                  
                                ToRegister  <= "000";
                                MemWrite    <= '0';
                                StoreSel    <= '0';
                                ALUSrc      <= '1';                                
                                ALUOp       <= "100";
                                WriteReg    <= '1';
                                MulOp       <= '0';
                                MemRead     <= '0';
                                MuxCctrl    <= '0';
                                Branch      <= '0';
                            when "0100000" =>               --SUB
                                  
                                ToRegister  <= "000";
                                MemWrite    <= '0';
                                StoreSel    <= '0';
                                ALUSrc      <= '1';
                                ALUOp       <= "101";
                                WriteReg    <= '1'; 
                                MulOp       <= '0';
                                MemRead     <= '0';
                                MuxCctrl    <= '0';
                                Branch      <= '0';
                            when "0000001" =>               --mul
                                 
                                  
                                ToRegister  <= "110";
                                MemWrite    <= '0';
                                StoreSel    <= '0';
                                ALUSrc      <= '1';
                                ALUOp       <= "101";
                                WriteReg    <= '1';
                                MulOp       <= '0';    
                                MemRead     <= '0';
                                Branch      <= '0';
                                MuxCctrl    <= '1';
                            when others =>                  --not included instructions
                                 
                                  
                                ToRegister  <= "000";
                                MemWrite    <= '0';
                                StoreSel    <= '0';
                                ALUSrc      <= '0';
                                ALUOp       <= "000";
                                WriteReg    <= '0'; 
                                MulOp       <= '0';  
                                MemRead     <= '0';
                                MuxCctrl    <= '0';
                                Branch      <= '0';
                        end case;
                    when "001" =>   
                        case funct7 is
                            when "0000001" =>               --MULH
                                 
                                  
                                ToRegister  <= "110";
                                MemWrite    <= '0';
                                StoreSel    <= '0';
                                ALUSrc      <= '1';                                
                                ALUOp       <= "100";
                                WriteReg    <= '1';
                                MulOp       <= '1';  
                                MemRead     <= '0';
                                Branch      <= '0';
                                MuxCctrl    <= '1';
                            when others =>                  --SLL
                                 
                                  
                                ToRegister  <= "000";
                                MemWrite    <= '0';
                                StoreSel    <= '0';
                                ALUSrc      <= '1';
                                ALUOp       <= "110";
                                WriteReg    <= '1';
                                MulOp       <= '0';
                                MemRead     <= '0';  
                                MuxCctrl    <= '0';
                                Branch      <= '0';
                            end case;
                    when "010" =>                           --SLT
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '1';
                        ALUOp       <= "011";
                        WriteReg    <= '1';
                        MulOp       <= '0';
                        MemRead     <= '0';  
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when "100" =>                           --XOR
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '1';
                        ALUOp       <= "010";
                        WriteReg    <= '1';
                        MulOp       <= '0';
                        MemRead     <= '0';  
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when "101"  =>                          --SRL
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '1';
                        ALUOp       <= "111";
                        WriteReg    <= '1';
                        MulOp       <= '0';
                        MemRead     <= '0';  
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when "110"  =>                          --OR
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '1';
                        ALUOp       <= "001";
                        WriteReg    <= '1';
                        MulOp       <= '0';
                        MemRead     <= '0';  
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when "111"  =>                          --AND
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '1';
                        ALUOp       <= "000";
                        WriteReg    <= '1';
                        MulOp       <= '0';
                        MemRead     <= '0';  
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when others =>
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '0';
                        ALUOp       <= "000";
                        WriteReg    <= '0';
                        MulOp       <= '0';
                        MemRead     <= '0';  
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                end case;
            when "0010011" =>                       --I-type immediate arithm
                case funct3 is
                    when "000" =>                   --ADDI
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '0';
                        ALUOp       <= "100";
                        WriteReg    <= '1';
                        MulOp       <= '0';
                        MemRead     <= '0';  
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when "111" =>                   --ANDI
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '0';
                        ALUOp       <= "000";
                        WriteReg    <= '1';
                        MulOp       <= '0';
                        MemRead     <= '0';  
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when "100" =>                   --XORI
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '0';
                        ALUOp       <= "010";
                        WriteReg    <= '1';
                        MulOp       <= '0';
                        MemRead     <= '0';  
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when "110" =>                   --ORI
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '0';
                        ALUOp       <= "001";
                        WriteReg    <= '1';
                        MulOp       <= '0';
                        MemRead     <= '0';  
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when others =>
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '0';
                        ALUOp       <= "000";
                        WriteReg    <= '0'; 
                        MulOp       <= '0';   
                        MemRead     <= '0';                                
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                end case;
                when "0000011" =>                       --I-type LOADS
                case funct3 is
                    when "000" =>                   --LB
                         
                          
                        ToRegister  <= "001";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '0';
                        ALUOp       <= "100";
                        WriteReg    <= '1';
                        MulOp       <= '0';
                        MemRead     <= '1';
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when "010" =>                   --LW
                         
                          
                        ToRegister  <= "010";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '0';
                        ALUOp       <= "100";
                        WriteReg    <= '1';
                        MulOp       <= '0';
                        MemRead     <= '1';
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when others =>
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '0';
                        ALUOp       <= "000";
                        WriteReg    <= '0';    
                        MulOp       <= '0';      
                        MemRead     <= '0';                       
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                end case;
                when "0100011" =>                       --Stores
                case funct3 is
                    when "000" =>                   --SB
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '1';
                        StoreSel    <= '1';
                        ALUSrc      <= '0';
                        ALUOp       <= "100";
                        WriteReg    <= '0';
                        MulOp       <= '0';
                        MemRead     <= '0';  
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when "010" =>                   --SW
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '1';
                        StoreSel    <= '0';
                        ALUSrc      <= '0';
                        ALUOp       <= "100";
                        WriteReg    <= '0';
                        MulOp       <= '0';
                        MemRead     <= '0';  
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when others =>
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '0';
                        ALUOp       <= "000";
                        WriteReg    <= '0';   
                        MulOp       <= '0';         
                        MemRead     <= '0';                 
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                end case;
                when "1100011" =>                       --Branches
                case funct3 is
                    when "000" =>                   --BEQ
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '1';
                        ALUOp       <= "101";
                        WriteReg    <= '0';
                        MulOp       <= '0';
                        MemRead     <= '0';  
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when "001" =>                   --BNE
                         
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '1';
                        ALUOp       <= "101";
                        WriteReg    <= '0';
                        MulOp       <= '0';
                        MemRead     <= '0';
                        MuxCctrl    <= '0';
                        Branch      <= '1';
                    when "100" =>                  --BLT (signed)
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '1';
                        ALUOp       <= "101";
                        WriteReg    <= '0';
                        MulOp       <= '0';
                        MemRead     <= '0';  
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when "101" =>                  --BGE (signed)
                         

                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '1';
                        ALUOp       <= "101";
                        WriteReg    <= '0';
                        MulOp       <= '0';
                        MemRead     <= '0';  
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                    when others =>
                         
                          
                        ToRegister  <= "000";
                        MemWrite    <= '0';
                        StoreSel    <= '0';
                        ALUSrc      <= '0';
                        ALUOp       <= "000";
                        WriteReg    <= '0';      
                        MulOp       <= '0';    
                        MemRead     <= '0';                 
                        MuxCctrl    <= '0';
                        Branch      <= '0';
                end case;
                when "1100111" =>                  --JALR: rd = PC+4 ; next PC = (rs1 + imm) and 0xFFFFFFFE (ALU adds rs1 + imm, see DataPath)
                     
                      
                    ToRegister  <= "101";           --PC+4
                    MemWrite    <= '0';
                    StoreSel    <= '0';
                    ALUSrc      <= '0';           --immediate as second ALU operand
                    ALUOp       <= "100";           --ADD: rs1 + immediate
                    WriteReg    <= '1';
                    MulOp       <= '0';
                    MemRead     <= '0';  
                    MuxCctrl    <= '0';
                    Branch      <= '0';
                when "1101111" =>                  --JAL: rd = PC+4 ; next PC = PC + imm (branch adder in DataPath)
                     
                    ToRegister  <= "101";           --PC+4
                    MemWrite    <= '0';
                    StoreSel    <= '0';
                    ALUSrc      <= '1';
                    MulOp       <= '0';
                    ALUOp       <= "101";
                    WriteReg    <= '1';           --write PC+4 to rd (x0 stays protected in Reg_File)
                    MemRead     <= '0';  
                    MuxCctrl    <= '0';
                    Branch      <= '0';
                when others =>                  
                     
                      
                    ToRegister  <= "000";           
                    MemWrite    <= '0';
                    StoreSel    <= '0';
                    ALUSrc      <= '0';
                    ALUOp       <= "000";
                    WriteReg    <= '0';
                    MulOp       <= '0';
                    MemRead     <= '0';  
                    MuxCctrl    <= '0';
                    Branch      <= '0';
        end case;    
    end process;
end arch_Control ; -- arch_Control