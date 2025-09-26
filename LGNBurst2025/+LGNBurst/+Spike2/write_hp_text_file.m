function write_hp_text_file(excelFile, txtFile)

    % Read the Excel file into a table
    T = readtable(excelFile);

    % Open the output text file for writing
    fid = fopen(txtFile, 'w');
    if fid == -1
        error('Could not open file %s for writing.', txtFile);
    end

    % Loop through each row of the table
    for i = 1:height(T)
        % Extract values
        fileName = T.FileName{i};
        channel = T.ContinuousChannel(i);
        animal = T.AnimalName{i};

        % Write formatted line: "FileName" \t Channel \t "AnimalName"
        fprintf(fid, '"%s"\t%d\t"%s"\n', fileName, channel, animal);
    end

    % Write the last line as "end"
    fprintf(fid, 'end\n');

    % Close the file
    fclose(fid);

    fprintf('Conversion complete. Text file saved to %s\n', txtFile);
end
