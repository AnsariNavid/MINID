
load('rounded_inversion.mat')
load('integer_inversion.mat')
% load('rounded_inversion_2_6_9_10')
% for i=[2,6,9,10]
%     rounded_spec_all{i} = rounded_spec_all_2_6_9_10{i};
%     obj_val_all{i} = obj_val_all_2_6_9_10{i};
% end



h=figure;
for i=1:16
    subplot(4,4,i)
    plot(400:10:700, optimal_integer_spec_all{i},'Color','[0.9290 0.6940 0.1250]','LineWidth',1.2)
    hold on
     plot(400:10:700, gt_spec_all{i},'Color','[0.4660 0.6740 0.1880]','LineWidth',1.2)

    hold on
    plot(400:10:700, rounded_spec_all{i},'--','Color','[0.1 0.2 0.8]','LineWidth',1.2)

    set(gca,'yTick',[])
    set(gca,'xTick',[])
xlim([400,700])
ylim([0 1])
    if ~mod(i+3,4)
        set(gca,'yTick',[0 1])
    end
    if i>=13
        set(gca,'xTick',[400 700])
    end

end

ylabel('Reflectance factor')
xlabel('Wavelength (nm)')
 legend('Discrete inversion','GT','Rounded continuous inversion')
%  subplot(4,6,16)

set(h,'Units','Inches');
pos = get(h,'Position');
set(h,'PaperUnits','Inches','PaperSize',[pos(3), pos(4)])
name_tmp='contoning_integer_inversion.pdf';
print(h,name_tmp,'-dpdf','-r0')
% mean(cell2mat(obj_all))
% error_optima = mean(cell2mat(obj_all))
% error_rounded =mean(cell2mat(obj_val_all))