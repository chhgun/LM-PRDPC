function [AMI,ARI,NMI] = evaluation(true_labels,labels,n)
% ACC =Caculate_ACC(true_labels,labels);
NMI = Caculate_NMI(true_labels,labels);
ARI = Caculate_ARI(true_labels,labels,n);
AMI = Caculate_AMI(true_labels,labels);
% RI = Caculate_RI(true_labels,labels);
% FMI = Caculate_FMI(true_labels,labels);

%Purity = Caculate_Purity(true_labels,labels,app);
% RI = Caculate_RI(true_labels,labels);
% fprintf('Evaluation：NMI=%.4f，ARI=%.4f，purity=%.4f\n',NMI,ARI,purity);
fprintf('Evaluation：AMI=%.4f，ARI=%.4f，NMI=%.4f\n',AMI,ARI,NMI); %\n 表示换行
end

